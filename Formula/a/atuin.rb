class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  license "MIT"

  stable do
    url "https://github.com/atuinsh/atuin/releases/download/v18.25.1/source.tar.gz"
    sha256 "ee4114ceada5d0acf000b306a1a1479ba6dd1f9fec69612f511a013ffa6fcd12"

    # Readd dotfile feature
    patch do
      url "https://www.surge.box.ca/files/atuin-readd-dotfiles-stable.patch"
      sha256 "b09eaf9d20a916ba709a0948406f7ad9c746914d1059cd70b894bc074550e40f"
      type :unofficial
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/otsge/draft"
    manifest_sha256 "511a83a7dc21f2f7aba4eb79cefa7d0d1fb8333fb77dd58c9a9ab48ac1dc3128"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a372ede9312498c7a732bfb643fc66b3ac25a7dff82942d8815141033c3f537c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9270e3500ab7e1affffd6cfa6fccdd41c5eae83ae133d1d377b9fce8b1b96b37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "13bda62d848248e50121a69f3c1d47a9d0f86bcdfa7b6f235770e27ddc8a6565"
    sha256 cellar: :any,                 arm64_linux:       "ee0eb62363e3a32daa9e3e38a640f34439896d67c15bd482d7549f03a090ed39"
    sha256 cellar: :any,                 x86_64_linux:      "8d4f9bd8ffc51c686f706b34f16da7b2a338eb0c14d0214e127cd0a6fcbfff2b"
  end

  head do
    url "https://github.com/atuinsh/atuin.git", branch: "main"

    # Readd dotfile feature
    patch do
      url "https://www.surge.box.ca/files/atuin-readd-dotfiles-head.patch"
      sha256 "0ec016229b1d6481ed96ea452bab9e060c9c4f92ac5eac3b3c236d0c9d7be92b"
      type :unofficial
    end
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/atuin")

    generate_completions_from_executable(bin/"atuin", "gen-completion", "--shell",
                                                      shells: [:bash, :zsh, :fish, :pwsh])
  end

  service do
    run [opt_bin/"atuin", "daemon", "start"]
    keep_alive true
    log_path var/"log/atuin.log"
    error_log_path var/"log/atuin.log"
  end

  test do
    # or `atuin init zsh` to setup the `ATUIN_SESSION`
    ENV["ATUIN_SESSION"] = "random"
    assert_match "autoload -U add-zsh-hook", shell_output("#{bin}/atuin init zsh")
    assert shell_output("#{bin}/atuin history list").blank?
  end
end
