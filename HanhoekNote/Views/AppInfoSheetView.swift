import SwiftUI

/// App Store 등록 정보와 같은 주소를 가리키는 외부 링크 모음 (store/listing.md와 함께 고친다)
enum AppLinks {
    static let privacyPolicy = URL(string: "https://hye-ung97.github.io/geulgyeol/privacy.html")!
    static let support = URL(string: "https://hye-ung97.github.io/geulgyeol/support.html")!
    static let contactEmail = "hysubyou@gmail.com"
    static let contactMail = URL(string: "mailto:\(contactEmail)")!
}

/// 07. 앱 정보 시트 (버전 · 개인정보 처리방침 · 문의 · 글귀 출처 · 글꼴 라이선스)
struct AppInfoSheetView: View {
    @ObservedObject var store: PracticeStore
    @Environment(\.dismiss) private var dismiss

    @State private var isShowingLicenseText = false

    private var l10n: L10n { store.l10n }

    private var versionText: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "-"
        let build = info?["CFBundleVersion"] as? String ?? "-"
        return "\(version) (\(build))"
    }

    private var licenseText: String {
        guard let url = Bundle.main.url(forResource: "OFL", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return "" }
        return text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    appCard

                    section(title: l10n.t("개인정보", "Privacy")) {
                        bodyText(l10n.t(
                            "글결은 개인정보를 수집하지 않아요. 쓴 글씨, 연습 기록, 직접 넣은 문장과 글꼴, 설정은 모두 이 기기 안에만 저장돼요.",
                            "Geulgyeol does not collect personal data. Your handwriting, practice history, custom prompts, imported fonts and settings stay on this device."
                        ))
                        linkRow(icon: "hand.raised", title: l10n.t("개인정보 처리방침 보기", "Read the Privacy Policy"), url: AppLinks.privacyPolicy)
                    }

                    section(title: l10n.t("지원 · 문의", "Support")) {
                        linkRow(icon: "questionmark.circle", title: l10n.t("지원 페이지", "Support page"), url: AppLinks.support)
                        linkRow(icon: "envelope", title: AppLinks.contactEmail, url: AppLinks.contactMail)
                    }

                    section(title: l10n.t("글귀 출처", "Text Sources")) {
                        bodyText(l10n.t(
                            "한국어 시와 산문은 저작권 보호 기간이 끝난 작품(한국저작권위원회 공유마당 만료저작물)이고, 영어 글귀는 퍼블릭 도메인 작품이에요. 『논어』 · 『도덕경』 구절과 에머슨의 글은 글결이 원문에서 직접 옮겼어요. 글귀마다 작가와 출처를 함께 보여 드려요.",
                            "Korean poems and prose are works whose copyright has expired (Korea Copyright Commission, Gongu Madang). English texts are in the public domain. Lines from the Analects, the Dao De Jing and Emerson were translated by Geulgyeol directly from the originals. Each text shows its author and source."
                        ))
                    }

                    section(title: l10n.t("글꼴 라이선스", "Font Licenses")) {
                        bodyText(l10n.t(
                            "앱에 들어 있는 글꼴 21종은 모두 SIL Open Font License 1.1을 따릅니다. 각 글꼴의 저작권 표시와 라이선스 전문은 아래에서 볼 수 있어요.",
                            "All 21 bundled fonts are licensed under the SIL Open Font License 1.1. Copyright notices and the full license text are below."
                        ))
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) { isShowingLicenseText.toggle() }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "doc.text")
                                    .font(.system(size: 14, weight: .semibold))
                                    .frame(width: 18)
                                Text(isShowingLicenseText
                                     ? l10n.t("라이선스 전문 접기", "Hide license text")
                                     : l10n.t("라이선스 전문 보기", "Show license text"))
                                    .font(.system(size: 13, weight: .semibold))
                                Spacer()
                                Image(systemName: isShowingLicenseText ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundStyle(Theme.sage)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 11)
                            .background(Theme.surfaceSoft)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        if isShowingLicenseText {
                            Text(licenseText)
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Theme.inkSecondary)
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(Theme.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous).stroke(Theme.border, lineWidth: 1))
                        }
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .padding(24)
        .background(Theme.surfacePaper)
    }

    private var header: some View {
        HStack {
            Text(l10n.t("앱 정보", "About"))
                .font(.system(size: 19, weight: .heavy))
                .foregroundStyle(Theme.inkPrimary)
            Spacer()
            Button(l10n.close) { dismiss() }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
                .padding(.horizontal, 14)
                .frame(height: 34)
                .background(Theme.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong, lineWidth: 1))
                .buttonStyle(.plain)
        }
        .padding(.bottom, 12)
        .overlay(alignment: .bottom) { Divider().overlay(Theme.border) }
    }

    private var appCard: some View {
        HStack(spacing: 14) {
            Image("BrandMark")
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(l10n.appName)
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundStyle(Theme.inkPrimary)
                Text(l10n.appTagline)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.inkSecondary)
                Text(l10n.t("버전 \(versionText)", "Version \(versionText)"))
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Theme.inkSubtle)
            }
            Spacer()
        }
        .padding(16)
        .background(Theme.surfaceSoft)
        .clipShape(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.radiusWidget, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Theme.inkPrimary)
            content()
        }
    }

    private func bodyText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundStyle(Theme.inkSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func linkRow(icon: String, title: String, url: URL) -> some View {
        Link(destination: url) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 18)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(Theme.sage)
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(Theme.surfaceSoft)
            .clipShape(RoundedRectangle(cornerRadius: Theme.radiusControl, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
