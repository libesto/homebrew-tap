cask "gifski" do
  version "3.0.3"
  sha256 "8e4c2d85902add0a9d149ac85d26ffc5c42bfb498066d4ee7abf952e15df50ed"

  url "https://www.dropbox.com/scl/fi/kavioam2qu6feughgznl7/Gifski-1781358496.zip?rlkey=2yk36qdq3t7jitmdmptakh6si&raw=1",
      verified: "dropbox.com/"
  name "Gifski"
  desc "Convert videos to high-quality GIFs"
  homepage "https://github.com/sindresorhus/Gifski"

  livecheck do
    url "https://raw.githubusercontent.com/sindresorhus/Gifski/main/readme.md"
    regex(/\*\*Non-App Store version\*\*.*?\[Download\]\([^)]+\)\s+\*\((\d+\.\d+\.\d+)\s+.\s+macOS/m)
  end

  depends_on macos: ">= :tahoe"

  app "Gifski.app"

  uninstall quit: "com.sindresorhus.Gifski"
end
