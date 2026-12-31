class SmithyCli < Formula
  desc "Coding-agent workbench: plan, build and ship changes with any harness"
  homepage "https://github.com/sthbryan/smithy"
  license "Apache-2.0"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/sthbryan/smithy/releases/download/v0.33.0/smithy-darwin-arm64.tar.gz"
      sha256 "af633eb6cd4ba47929f1891d996c568f589fc86f505dd3f5fafba3925dc6d220"
    end
    on_intel do
      url "https://github.com/sthbryan/smithy/releases/download/v0.33.0/smithy-darwin-amd64.tar.gz"
      sha256 "6683c360bf76b7b7c76e97c2d23f1ce3bf286b842052e368a870fa8352acaf78"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sthbryan/smithy/releases/download/v0.33.0/smithy-linux-arm64.tar.gz"
      sha256 "eae96efde5f5697e74c64bc8a5148c464d5852f458b94074395d15b78227be93"
    end
    on_intel do
      url "https://github.com/sthbryan/smithy/releases/download/v0.33.0/smithy-linux-amd64.tar.gz"
      sha256 "9801e69d8e1f9348c534e1f70f02cfc5857832d55b01d498043321b6a6ca4b89"
    end
  end

  # Both install bin/smithy: the AWS Smithy CLI in this tap is a different tool.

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
