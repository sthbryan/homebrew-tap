cask "smithy-desktop" do
  version "0.30.2"
  sha256 "a4a37b23c7eeff8751fbe8b79448ab6cd1d5c82cb610a1c4a54bae9cb0476f66"

  url "https://github.com/Zovaris/smithy/releases/download/v#{version}/smithy-desktop-darwin-aarch64.dmg"
  name "smithy"
  desc "Desktop window for smithy sessions, inbox and servers"
  homepage "https://github.com/Zovaris/smithy"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The release pipeline only ships an Apple Silicon build.
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "smithy.app"

  # Not notarized: Homebrew quarantines every download, and Gatekeeper would refuse the app.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/smithy.app"]
  end

  zap trash: [
    "~/Library/Application Support/com.justcallmebryan.smithy",
    "~/Library/Caches/com.justcallmebryan.smithy",
    "~/Library/Preferences/com.justcallmebryan.smithy.plist",
    "~/Library/WebKit/com.justcallmebryan.smithy",
  ]

  caveats <<~EOS
    The app opens this machine's smithy daemon, so install the CLI too:
      brew install sthbryan/tap/smithy-cli
    It updates itself from the tray (Check for updates).
  EOS
end
