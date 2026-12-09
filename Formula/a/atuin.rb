class Atuin < Formula
  desc "Improved shell history for zsh, bash, fish and nushell"
  homepage "https://atuin.sh/"
  license "MIT"

  stable do
    url "https://github.com/atuinsh/atuin/releases/download/v18.27.0/source.tar.gz"
    sha256 "651c85e071d5cb0c49ec30b2b52b79b166a7d3e7d1693662fadd16ad9ada913a"

    # Readd dotfile feature
    patch do
      url "https://www.surge.box.ca/files/atuin-readd-dotfiles-stable.patch"
      sha256 "e1793ac9bbb5d008d941ad134cbfd3269ad810ea107d408d1f255ff4ec61a4f3"
      type :unofficial
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/otsge/draft"
    manifest_sha256 "5a7e94f5c80198ad295866754b5db2e8efafffdb9d5260a14cfdc72afc80cd2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "78506c2568283c12beaab6f987bbd0c4b1dde314faa35b63bea5854dc2d1b9dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6c35ed4e3d77600943368a57f247702321879da26022c6f3a344e8062affbf8e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "746f903ba32aa04a6f333dc2686d970f2a1f67afc77ed87522c7906749a8bf68"
    sha256 cellar: :any,                 arm64_linux:       "ebb21a167d804c74a5f35efe384c7671ae7460b6d0804915c42909c00de41789"
    sha256 cellar: :any,                 x86_64_linux:      "3b89ce58407b9e42df322c103e18d42a3cd4fc8494df2e36ff14a1e768b46679"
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
