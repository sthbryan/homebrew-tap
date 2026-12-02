class Yir < Formula
  desc "Your year on GitHub as a local report of PRs, commits and reviews"
  homepage "https://github.com/sthbryan/year-in-review"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/sthbryan/year-in-review/releases/download/v0.7.1/yir-darwin-arm64"
      sha256 "489a104c9817190c623f656690d558f257c106c8e5153264d93b7fa70b8b46c5"
    end
    on_intel do
      url "https://github.com/sthbryan/year-in-review/releases/download/v0.7.1/yir-darwin-amd64"
      sha256 "7dfc2042d041dbbc03ce2afb6dab44e7909eeae1960877eb170f5670c6e15695"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sthbryan/year-in-review/releases/download/v0.7.1/yir-linux-arm64"
      sha256 "c50a1362d580ecd4557c61d2de1bbe45f1a59a02266670cbe77a293b7cc2a633"
    end
    on_intel do
      url "https://github.com/sthbryan/year-in-review/releases/download/v0.7.1/yir-linux-amd64"
      sha256 "670babc2320e4b7b4a73a032611f65397b04f2b0941d486003a4ed7cd8c504fc"
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "yir-darwin-arm64" => "yir"
    elsif OS.mac?
      bin.install "yir-darwin-amd64" => "yir"
    elsif Hardware::CPU.arm?
      bin.install "yir-linux-arm64" => "yir"
    else
      bin.install "yir-linux-amd64" => "yir"
    end

    return unless OS.mac?

    system "codesign", "--force", "--sign", "-", bin/"yir"
    system "xattr", "-cr", bin/"yir"
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      yir is not notarized. If macOS blocks the binary, run:

        codesign --force --sign - #{opt_bin}/yir
        xattr -cr #{opt_bin}/yir
    EOS
  end

  test do
    assert_match "yir v#{version}", shell_output("#{bin}/yir --version")
  end
end
