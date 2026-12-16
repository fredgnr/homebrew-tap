class GoplsMcpProxy < Formula
  desc "Refresh MCP stdio backends when workspace inputs change"
  homepage "https://github.com/fredgnr/gopls-mcp-proxy"
  # Generated for 0.10.0 from the published release.

  on_macos do
    on_arm do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.10.0/gopls-mcp-proxy_v0.10.0_darwin_arm64.tar.gz"
      sha256 "ff7819ed714d5158e1cdb1f962558268cc35a8d4388a4db414624d19911fb7f5"
    end
    on_intel do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.10.0/gopls-mcp-proxy_v0.10.0_darwin_amd64.tar.gz"
      sha256 "d31e948206c7f7870954ac7dd6b132b0845e71a3800842414e34b3536c76bc01"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.10.0/gopls-mcp-proxy_v0.10.0_linux_arm64.tar.gz"
      sha256 "4fb50a0b86c009b6f05b6bcd523e5fdf8df41164f8d0d6972be4dfdee1490057"
    end
    on_intel do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.10.0/gopls-mcp-proxy_v0.10.0_linux_amd64.tar.gz"
      sha256 "963ddfab33a31427484a58a9dcb4c2f5849d3d984d411b7f6a4150bdf60e9e39"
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
