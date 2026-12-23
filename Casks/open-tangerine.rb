cask "open-tangerine" do
  version "0.1.11"
  sha256 "6502eb1ac7f617e8049319dd2dd47d38ac6ba926b3213a02836576383a78f964"

  url "https://github.com/sintaxerrorpvtltd/Open-Tangerine/releases/download/v#{version}/Open-Tangerine-#{version}-macOS.zip",
      verified: "github.com/sintaxerrorpvtltd/Open-Tangerine/"
  name "Open Tangerine"
  desc "Local file converter and toolbox"
  homepage "https://sintaxerrorpvtltd.github.io/Open-Tangerine/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sequoia"

  app "Open Tangerine.app"

  uninstall quit: "com.syntaxerror.opentangerine"

  caveats <<~EOS
    This developer trial is ad-hoc signed and not notarized. macOS may block the first launch.
    Follow the per-app opening instructions on the vendor website; do not disable Gatekeeper globally.
  EOS
end
