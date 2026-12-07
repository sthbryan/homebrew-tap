class Rella < Formula
  desc "Scheduled development cache cleanup for Go, Rust, Node, Homebrew and pnpm"
  homepage "https://github.com/Zovaris/rella"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.0/rella-macos-arm64"
      sha256 "cfd89e6e0a160aaa9afaa305512c4bb91510330d946b8205a8c5dc09381030a4"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.0/rella-macos-x64"
      sha256 "798c0df20e3021fb6ca6c696e133ec3003ebaa85fe5af818aa613cba522f0fea"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.0/rella-linux-arm64"
      sha256 "5dea2e73055cd37fa358197f506bcf6a5b80d38bf795b8d7c9c29fabffe0c668"
    end
    on_intel do
      url "https://github.com/Zovaris/rella/releases/download/v0.4.0/rella-linux-x64"
      sha256 "5f38ff068bc453472b852a1b4b3e503819808914a51baee611e19a42c28e8d60"
    end
  end

  def install
    # The release pipeline publishes raw binaries (no tarball wrapper); install
    # under the canonical `rella` name regardless of the URL suffix.
    if OS.mac? && Hardware::CPU.arm?
      bin.install "rella-macos-arm64" => "rella"
    elsif OS.mac?
      bin.install "rella-macos-x64" => "rella"
    elsif Hardware::CPU.arm?
      bin.install "rella-linux-arm64" => "rella"
    else
      bin.install "rella-linux-x64" => "rella"
    end

    return unless OS.mac?

    system "codesign", "--force", "--sign", "-", bin/"rella"
    system "xattr", "-cr", bin/"rella"
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      rella is not notarized. If macOS blocks the binary, run:

        codesign --force --sign - #{opt_bin}/rella
        xattr -cr #{opt_bin}/rella
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rella version")
  end
end
