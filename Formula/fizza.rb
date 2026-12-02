class Fizza < Formula
  desc "Local kanban board for humans and coding agents"
  homepage "https://github.com/sthbryan/fizza"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/sthbryan/fizza/releases/download/v1.1.0/fizza_1.1.0_darwin_arm64.tar.gz"
      sha256 "617c93ff59c70feb6b35e1de47e75389980d1509eee32dcb2420d2949bff47bb"
    end
    on_intel do
      url "https://github.com/sthbryan/fizza/releases/download/v1.1.0/fizza_1.1.0_darwin_amd64.tar.gz"
      sha256 "944bc96cca100c3dd73c75eabedf16b99973285cb85a8aef2957c4dd97e92bb7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sthbryan/fizza/releases/download/v1.1.0/fizza_1.1.0_linux_arm64.tar.gz"
      sha256 "b2d88d26b5af9d9d3c6b852e2e3210d9a8e8993bd4ee2e04b8b4027d4072d57c"
    end
    on_intel do
      url "https://github.com/sthbryan/fizza/releases/download/v1.1.0/fizza_1.1.0_linux_amd64.tar.gz"
      sha256 "1a835cc1b0fa1d4c85d4122ec461a15ce91a3d3ff3ddd5e2194e90274e145d88"
    end
  end

  def install
    bin.install "fizza"

    return unless OS.mac?

    system "codesign", "--force", "--sign", "-", bin/"fizza"
    system "xattr", "-cr", bin/"fizza"
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      Fizza is not notarized. If macOS blocks the binary, run:

        codesign --force --sign - #{opt_bin}/fizza
        xattr -cr #{opt_bin}/fizza
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fizza --version")
  end
end
