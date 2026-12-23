# typed: false
# frozen_string_literal: true

# Homebrew Formula for TokenLive all-in-one.
#
# Local install (sibling gateway + admin checkouts):
#   ./scripts/brew-install-local.sh
#
# After install:
#   brew services start tokenlive   # when formula is registered
#   tokenlive-start                 # LaunchAgent helper
#   tokenlive                       # foreground (paths baked in)
#
class Tokenlive < Formula
  desc "TokenLive all-in-one LLM API gateway and admin console"
  homepage "https://github.com/tokenlive/tokenlive-standalone"
  version "1.2.0"
  license "Apache-2.0"

  if Hardware::CPU.intel?
    url "https://github.com/tokenlive/tokenlive-standalone/releases/download/v1.2.0/tokenlive-1.2.0-darwin-amd64.tar.gz"
    sha256 "14ae23fec24355eeec0b8b9012dd7b6a6d2adcb48098a503a37197c4d6bcb529"
  else
    url "https://github.com/tokenlive/tokenlive-standalone/releases/download/v1.2.0/tokenlive-1.2.0-darwin-arm64.tar.gz"
    sha256 "e33eecca2c1b0587dc0b30b43348b7688f02fe5e05686b09f722d1a73241fb17"
  end

  def install
    bin.install "bin/tokenlive"
    (pkgshare/"admin").install Dir["share/tokenlive/admin/*"]
    (pkgshare/"web").mkpath
    (pkgshare/"web").install Dir["share/tokenlive/web/*"] if Dir["share/tokenlive/web/*"].any?
    libexec.install "libexec/install-brew-config.sh"
    (libexec/"tokenlive-install-channel").write("homebrew\n")

    (etc/"tokenlive").mkpath
    system "bash",
           libexec/"install-brew-config.sh",
           buildpath/"etc/tokenlive/config.yml",
           etc/"tokenlive"

    rm_f etc/"tokenlive/config.example.yml"
    (etc/"tokenlive").install "etc/tokenlive/config.example.yml"
    (var/"tokenlive").mkpath
  end

  def caveats
    <<~EOS
      Start:
        brew services start tokenlive
        # or: tokenlive

      Logs & Status:
        tokenlive logs
        tokenlive logs -f
        tokenlive logs -e
        tokenlive logs --check
        tokenlive status

      Open http://127.0.0.1:2525 — login admin / admin
      Active config: #{etc}/tokenlive/config.yml
      Latest default: #{etc}/tokenlive/config.yml.default

      Modified active configs are preserved during upgrades. Compare with:
        diff #{etc}/tokenlive/config.yml #{etc}/tokenlive/config.yml.default
    EOS
  end

  # Binary-only service; conf/data/admin/web come from build-time defaults.
  service do
    run [opt_bin/"tokenlive"]
    keep_alive true
    working_dir var/"tokenlive"
    log_path var/"log/tokenlive.log"
    error_log_path var/"log/tokenlive.err.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tokenlive -version")
  end
end
