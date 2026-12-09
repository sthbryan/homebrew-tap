class SmithyCli < Formula
  desc "Coding-agent workbench: plan, build and ship changes with any harness"
  homepage "https://github.com/Zovaris/smithy"
  license "Apache-2.0"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/Zovaris/smithy/releases/download/v0.30.2/smithy-darwin-arm64.tar.gz"
      sha256 "65ec3c72dcd361ce73151fff0c2a1860f0b068d2b8fdd9315bed726282d4ca2a"
    end
    on_intel do
      url "https://github.com/Zovaris/smithy/releases/download/v0.30.2/smithy-darwin-amd64.tar.gz"
      sha256 "dee058209f038d18e104c625d99c25657b7c0f931ba5ac0f33fc335005e33850"
    end
    # The bundled rg of v0.30.2 links Homebrew's libpcre2-8; drop this once a release ships ripgrep 16.
    depends_on "pcre2"
  end

  on_linux do
    on_arm do
      url "https://github.com/Zovaris/smithy/releases/download/v0.30.2/smithy-linux-arm64.tar.gz"
      sha256 "52229d306e2458683ddf913b3c89338a221e3ce9f73e26546a1333459dc026f1"
    end
    on_intel do
      url "https://github.com/Zovaris/smithy/releases/download/v0.30.2/smithy-linux-amd64.tar.gz"
      sha256 "f5467cbe09a523114c63fb1fd17838b8e1d57582beadd8c5ed0c9733b3d47fd1"
    end
  end

  # Both install bin/smithy: the AWS Smithy CLI in this tap is a different tool.
  conflicts_with "smithy", because: "both install a `smithy` binary"

  def install
    # smithy finds smithy-md and its bundled rg next to its resolved path, so they stay private
    # in libexec instead of shadowing a ripgrep formula on PATH.
    libexec.install Dir["*"]
    bin.install_symlink libexec/"smithy"
    bin.install_symlink libexec/"smithy" => "smt"
  end

  def caveats
    <<~EOS
      Copy the skills into your coding agents with:
        smithy skills install

      `smt` is a short name for `smithy`. Update with `brew upgrade smithy-cli`, not `smithy update`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/smithy version")
    assert_match version.to_s, shell_output("#{bin}/smt version")
  end
end
