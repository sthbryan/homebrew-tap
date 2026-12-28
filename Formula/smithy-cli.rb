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
      url "https://github.com/sthbryan/smithy/releases/download/v0.32.0/smithy-darwin-arm64.tar.gz"
      sha256 "e85f70996140785fac41a7f928270b79a519a72a749c07c6ebdd259dd3ee3bb1"
    end
    on_intel do
      url "https://github.com/sthbryan/smithy/releases/download/v0.32.0/smithy-darwin-amd64.tar.gz"
      sha256 "cc5503fe1083c4fd8da715cb180e397c8442ff1f67b27fd21a85dd37e363e602"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sthbryan/smithy/releases/download/v0.32.0/smithy-linux-arm64.tar.gz"
      sha256 "7af4af054497a66d00383dca387f804241e06c2eb3b5ef628533438aeff74fe9"
    end
    on_intel do
      url "https://github.com/sthbryan/smithy/releases/download/v0.32.0/smithy-linux-amd64.tar.gz"
      sha256 "25c18923b8979767c06925df0cb0713b5c51564bc85698e5179a47341371a654"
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
