cask "pulso" do
  version "1.0.0"
  sha256 "af46e4ed3ec24cb000746390c7f773ff0d8466286af4c92cb254553bb32aa380"

  url "https://github.com/sthbryan/Pulso/releases/download/v#{version}/Pulso_#{version}_aarch64.dmg"
  name "Pulso"
  desc "Project commands, from the menu bar"
  homepage "https://github.com/sthbryan/Pulso"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The release pipeline only ships an arm64 DMG.
  depends_on arch: :arm64
  depends_on :macos

  app "Pulso.app"

  postflight_steps do
    run "/usr/bin/codesign", args: ["--force", "--deep", "--sign", "-", "{{appdir}}/Pulso.app"]
    run "/usr/bin/xattr", args: ["-cr", "{{appdir}}/Pulso.app"]
  end

  zap trash: [
    "~/Library/Application Support/com.justcallmebryan.pulso",
    "~/Library/Caches/com.justcallmebryan.pulso",
    "~/Library/Preferences/com.justcallmebryan.pulso.plist",
    "~/Library/WebKit/com.justcallmebryan.pulso",
  ]

  caveats <<~EOS
    Pulso is not notarized yet. The cask ad-hoc codesigns it and strips the
    quarantine attribute on install. If macOS still refuses to open it, run:

      codesign --force --deep --sign - #{appdir}/Pulso.app
      xattr -cr #{appdir}/Pulso.app
  EOS
end
