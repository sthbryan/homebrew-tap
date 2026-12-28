class FtmCli < Formula
  desc "Share your Foundry VTT world without port forwarding (CLI + local web)"
  homepage "https://github.com/sthbryan/ftm"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/sthbryan/ftm/releases/download/v1.1.0/ftm-macos-arm64"
      sha256 "94df8d385125add78ab57da943735a8999435f8d1f3f0e00d3ab16ead119072b"
    end
    on_intel do
      url "https://github.com/sthbryan/ftm/releases/download/v1.1.0/ftm-macos-x64"
      sha256 "2d0df3cda6e4dfd24d013a6e1ae9a83df57f1d98f7cc5eebb6fb0f2079632c8e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sthbryan/ftm/releases/download/v1.1.0/ftm-linux-arm64"
      sha256 "284d827bd193c5c07ef9af844be276924de55f04c55c95890d434acc6d1250dd"
    end
    on_intel do
      url "https://github.com/sthbryan/ftm/releases/download/v1.1.0/ftm-linux-x64"
      sha256 "bed93c2f1236ebbc5fdd8c798513fa1eece3b02a586bb5a4f6c199ed436a3136"
    end
  end

  def install
    # Release pipeline publishes raw binaries (no tarball wrapper); install
    # under the canonical `ftm` name regardless of the URL suffix.
    if OS.mac? && Hardware::CPU.arm?
      bin.install "ftm-macos-arm64" => "ftm"
    elsif OS.mac?
      bin.install "ftm-macos-x64" => "ftm"
    elsif Hardware::CPU.arm?
      bin.install "ftm-linux-arm64" => "ftm"
    else
      bin.install "ftm-linux-x64" => "ftm"
    end

    return unless OS.mac?

    system "codesign", "--force", "--sign", "-", bin/"ftm"
    system "xattr", "-cr", bin/"ftm"
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      ftm is not notarized. If macOS blocks the binary, run:

        codesign --force --sign - #{opt_bin}/ftm
        xattr -cr #{opt_bin}/ftm
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ftm --version")
  end
end
