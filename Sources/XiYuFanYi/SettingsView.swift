import SwiftUI
import AppKit

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel

    @State private var keyInput = ""
    @State private var keyConfirmation: String?
    @State private var showDeleteKeyConfirmation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                cloudCard
                appearanceCard
                versionFooter
            }
            .frame(maxWidth: 760)
            .padding(.horizontal, 38)
            .padding(.top, 42)
            .padding(.bottom, 42)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.never)
        .alert("删除已保存的 DeepSeek Key？", isPresented: $showDeleteKeyConfirmation) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                if model.deleteAPIKey() {
                    keyConfirmation = "Key 已从本机钥匙串删除。"
                }
            }
        } message: {
            Text("删除后无法翻译，直到重新填写 Key。当前输入和译文不受影响。")
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text("设置")
                        .font(RFont.pageTitle)
                        .foregroundStyle(RColor.textPrimary)
                    Text("AJUSTES")
                        .font(RFont.ui(9, weight: .semibold))
                        .tracking(1.7)
                        .foregroundStyle(RColor.accent.opacity(0.82))
                }
            }
            Spacer()
            Button {
                model.closeSettings()
            } label: {
                Label("返回翻译", systemImage: "chevron.left")
            }
            .buttonStyle(AppQuietButtonStyle())
            .keyboardShortcut(.cancelAction)
        }
    }

    private var cloudCard: some View {
        settingsCard(illustration: .conversation, title: "DeepSeek API") {
            VStack(alignment: .leading, spacing: 15) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(model.keychainHasKey ? RColor.success : RColor.textTertiary)
                        .frame(width: 7, height: 7)
                    Text(model.keychainHasKey ? "Key 已保存在本机钥匙串" : "尚未保存 Key")
                        .font(RFont.callout.weight(.medium))
                        .foregroundStyle(RColor.textPrimary)
                    Spacer()
                    if !model.keychainHasKey {
                        TonePill(text: "翻译需要 Key", icon: "key", tone: .warning)
                    }
                }

                HStack(spacing: 8) {
                    SecureField("粘贴 DeepSeek API Key", text: $keyInput)
                        .textFieldStyle(.plain)
                        .font(RFont.ui(13))
                        .foregroundStyle(RColor.textPrimary)
                        .padding(.horizontal, 12)
                        .frame(height: 36)
                        .background(RColor.fieldWash, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(RColor.subtleBorder, lineWidth: 1)
                        }
                        .onSubmit { saveKey() }

                    Button("保存到钥匙串") {
                        saveKey()
                    }
                    .buttonStyle(AppQuietButtonStyle())
                    .disabled(keyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    if model.keychainHasKey {
                        Button("删除") {
                            showDeleteKeyConfirmation = true
                        }
                        .buttonStyle(AppQuietButtonStyle())
                    }
                }

                if let keyConfirmation {
                    Text(keyConfirmation)
                        .font(RFont.caption)
                        .foregroundStyle(RColor.success)
                        .transition(.opacity)
                }
            }
        }
    }

    private var appearanceCard: some View {
        settingsCard(illustration: .sun, title: "外观") {
            HStack(spacing: 14) {
                Text("界面外观")
                    .font(RFont.body)
                    .foregroundStyle(RColor.textPrimary)
                    .frame(width: 92, alignment: .leading)
                Picker("界面外观", selection: Binding(
                    get: { model.appearance },
                    set: { model.appearance = $0 }
                )) {
                    ForEach(AppAppearance.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(maxWidth: 360)
                Spacer()
            }
        }
    }

    private var versionFooter: some View {
        Text(versionString)
            .font(RFont.ui(10))
            .foregroundStyle(RColor.textTertiary.opacity(0.86))
            .padding(.horizontal, 4)
    }

    private var versionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "西语翻译 v\(version) (\(build))"
    }

    private func saveKey() {
        if model.saveAPIKey(keyInput) {
            keyInput = ""
            keyConfirmation = "已保存到本机钥匙串。"
        }
    }

    @ViewBuilder
    private func settingsCard<Content: View>(
        illustration: AppIllustration,
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 11) {
                IllustrationIcon(name: illustration, fallbackSize: 14)
                    .frame(width: 26, height: 26)
                    .background(RColor.accentSoft, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                Text(title)
                    .font(RFont.cardTitle)
                    .foregroundStyle(RColor.textPrimary)
                Spacer(minLength: 12)
            }
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: RRadius.card, padding: 22)
    }
}
