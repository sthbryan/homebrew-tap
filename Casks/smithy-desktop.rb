cask "smithy-desktop" do
  version "0.32.0"
  sha256 "8a0dff1454f88b1950d62fe3eedad80fdda985c5a8a4f504fe813c41a905df60"

  url "https://github.com/sthbryan/smithy/releases/download/v#{version}/smithy-desktop-darwin-aarch64.dmg"
  name "Smithy"
  desc "Desktop window for smithy sessions, inbox and servers"
  homepage "https://github.com/sthbryan/smithy"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The release pipeline only ships an Apple Silicon build.
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Smithy.app"
  # The app carries the CLI of its own version. A dependency on smithy-cli would be refused: Homebrew
  # trusts only the package a person names. With smithy-cli installed, its command stays.
  binary "#{appdir}/Smithy.app/Contents/Resources/cli/smithy"
  binary "#{appdir}/Smithy.app/Contents/Resources/cli/smithy", target: "smt"

  # Not notarized: Homebrew quarantines every download, and Gatekeeper would refuse the app.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/Smithy.app"]
  end

  zap trash: [
    "~/Library/Application Support/com.justcallmebryan.smithy",
    "~/Library/Caches/com.justcallmebryan.smithy",
    "~/Library/Preferences/com.justcallmebryan.smithy.plist",
    "~/Library/WebKit/com.justcallmebryan.smithy",
  ]
end
