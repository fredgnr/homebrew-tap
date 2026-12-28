class GoplsMcpProxy < Formula
  desc "Refresh MCP stdio backends when workspace inputs change"
  homepage "https://github.com/fredgnr/gopls-mcp-proxy"
  # Generated for 0.11.0 from the published release.

  on_macos do
    on_arm do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.11.0/gopls-mcp-proxy_v0.11.0_darwin_arm64.tar.gz"
      sha256 "bc8be9006df42d12c97f067b0dccd19a134ef53400fad58c00abf466e41e173d"
    end
    on_intel do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.11.0/gopls-mcp-proxy_v0.11.0_darwin_amd64.tar.gz"
      sha256 "bca889d4d5425671c354c64ef30dae91f3c81d4291b720fe6153511b57851a26"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.11.0/gopls-mcp-proxy_v0.11.0_linux_arm64.tar.gz"
      sha256 "a35793fa6e62b639cfca3a6b85c2da765f10b39d6687225b649420acbd0c357a"
    end
    on_intel do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.11.0/gopls-mcp-proxy_v0.11.0_linux_amd64.tar.gz"
      sha256 "811d08769048afb2cc3a6fc17c54c3c62a424efd2d405d15065f34a06012d5b7"
    end
  end

  def install
    bin.install "gopls-mcp-proxy"
    doc.install "README.md", "BUILDINFO"
    doc.install "LICENSE.fsnotify" if File.exist?("LICENSE.fsnotify")
  end

  def caveats
    <<~EOS
      Go and gopls are not installed or configured by this formula.
      Install them yourself and make them available in your MCP host's PATH.
      Configure your MCP host to run:
        #{HOMEBREW_PREFIX}/bin/gopls-mcp-proxy
      Set its working directory to your Go project. To select a specific backend,
      use -- /absolute/path/to/gopls mcp; Go must still be available to gopls.
      Reconnect the MCP host after upgrading to start the new proxy version.
    EOS
  end

  test do
    require "open3"

    # The installed proxy must work without Go or gopls on PATH.
    ENV["PATH"] = testpath.to_s
    ["--version", "--help"].each do |argument|
      stdout, stderr, status = Open3.capture3(bin/"gopls-mcp-proxy", argument)
      assert_predicate status, :success?
      assert_empty stdout
      if argument == "--version"
        assert_match "gopls-mcp-proxy v#{version}", stderr
      else
        assert_match "Usage: gopls-mcp-proxy", stderr
      end
    end

    # A missing user-provided backend should fail with actionable guidance.
    workspace = testpath/"workspace"
    workspace.mkpath
    stdout, stderr, status = Open3.capture3(bin/"gopls-mcp-proxy", chdir: workspace)
    refute_predicate status, :success?
    assert_empty stdout
    assert_match "default gopls not found", stderr
    assert_match "install gopls or use -- program", stderr
  end
end
