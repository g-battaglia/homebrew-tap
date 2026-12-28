class TmuxAgentPanel < Formula
  desc "Monitor AI coding agents and switch between tmux sessions"
  homepage "https://github.com/g-battaglia/tmux-agent-panel"
  license "MIT"
  revision 1

  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/g-battaglia/tmux-agent-panel/releases/download/v0.14.1/tmux-agent-panel-0.14.1-aarch64-apple-darwin.tar.gz"
    sha256 "8d142e81ee0a283aa83d7f3cbdef31068e51d0d28cc58298b488cae0558cc619"
  else
    url "https://github.com/g-battaglia/tmux-agent-panel/archive/refs/tags/v0.14.1.tar.gz"
    sha256 "8b77c42808227c048574c80742888c8e72756c86c6ea268a0bd179d9a5ef8498"
    depends_on "rust" => :build
  end

  depends_on "tmux"

  def install
    # Keep the same relative paths as the plugin checkout. Both entry points
    # locate their own binary rather than running another copy from PATH.
    if File.exist?("Cargo.toml")
      system "cargo", "install", *std_cargo_args(root: libexec)
    else
      (libexec/"bin").install "bin/tmux-agent-sidebar"
    end
    libexec.install "agent-sidebar.conf", "tmux-agent-sidebar.tmux", "hook.sh", "opencode.js", "SKILL.md"
    # macOS can report the invoking symlink as the executable. Launch via opt
    # so both CLI names find hook.sh and emit paths that survive upgrades.
    bin.write_exec_script opt_libexec/"bin/tmux-agent-sidebar"
    bin.install_symlink bin/"tmux-agent-sidebar" => "tmux-agent-panel"
  end

  def caveats
    <<~EOS
      Add this line once to your tmux config, instead of a TPM installation:
        run-shell "#{opt_libexec}/tmux-agent-sidebar.tmux"

      Reload the config and press prefix + e to toggle the panel.
      Agent setup and CLI: #{opt_libexec}/SKILL.md
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/tmux-agent-panel --version").strip
    assert_path_exists libexec/"agent-sidebar.conf"
    assert_predicate libexec/"tmux-agent-sidebar.tmux", :executable?
    %w[claude codex].each do |agent|
      assert_match "#{opt_libexec}/hook.sh", shell_output("#{bin}/tmux-agent-panel setup #{agent}")
    end
  end
end
