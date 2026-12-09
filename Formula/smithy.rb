class Smithy < Formula
  desc "CLI for building, validating, querying, and iterating on Smithy models"
  homepage "https://smithy.io"
  license "Apache-2.0"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/smithy-lang/smithy/releases/download/1.75.1/smithy-cli-darwin-aarch64.zip"
      sha256 "ac60af10ad78e080caef3b7dda578d3abcc338533ca16f7e6c850a12cba6706c"
    end
    on_intel do
      url "https://github.com/smithy-lang/smithy/releases/download/1.75.1/smithy-cli-darwin-x86_64.zip"
      sha256 "7bd91cbde8b5c04ea2726ad4bc3822783c242af9d8683dd6df4ff9570d6b763b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/smithy-lang/smithy/releases/download/1.75.1/smithy-cli-linux-aarch64.zip"
      sha256 "6eba164319b5995429bcd29d8a3bc3c26772834f02547710e598c12dddf72608"
    end
    on_intel do
      url "https://github.com/smithy-lang/smithy/releases/download/1.75.1/smithy-cli-linux-x86_64.zip"
      sha256 "7437633f425fd9801fdfc84e5fe59df2f151a5b2d562de2dc29aae73949f81d0"
    end
  end

  # Zovaris smithy (smithy-cli) also installs bin/smithy.
  conflicts_with "smithy-cli", because: "both install a `smithy` binary"

  # The archive ships a self-contained Java runtime whose dylibs carry @rpath
  # ids and ad-hoc signatures. Let Homebrew keep them instead of rewriting the
  # ids to absolute Cellar paths, which would invalidate the signatures.
  preserve_rpath

  def install
    # Keep the whole runtime private to the formula so Homebrew does not link
    # the archive's java/keytool binaries into bin alongside smithy.
    libexec.install Dir["*"]
    bin.install_symlink "#{libexec}/bin/smithy" => "smithy"
  end

  post_install_steps do
    # The launcher looks for lib/smithy.aot; generate it so invocations do not
    # pay the JVM warm-up cost on every run.
    run "smithy", args: ["warmup"], base: :bin
  end

  test do
    assert_path_exists libexec/"lib/smithy.aot"
    assert_match version.to_s, shell_output("#{bin}/smithy --version")
    assert_match "Usage: smithy", shell_output("#{bin}/smithy --help")
  end
end
