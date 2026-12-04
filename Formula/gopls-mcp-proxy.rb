class GoplsMcpProxy < Formula
  desc "Refresh MCP stdio backends when workspace inputs change"
  homepage "https://github.com/fredgnr/gopls-mcp-proxy"
  # Generated for 0.9.0 from the published release.

  on_macos do
    on_arm do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.9.0/gopls-mcp-proxy_v0.9.0_darwin_arm64.tar.gz"
      sha256 "6999ef0e0f91e06678de82e8223656038a0c4fb4825ca1dcf77c8f179a895409"
    end
    on_intel do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.9.0/gopls-mcp-proxy_v0.9.0_darwin_amd64.tar.gz"
      sha256 "d788795630829f8ca08297e7bedb6e91f62582b011e9952ed353d0b44af470ca"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.9.0/gopls-mcp-proxy_v0.9.0_linux_arm64.tar.gz"
      sha256 "ef04179142e95eb21b5b0195c15f4f48ed55439c1766769a74eb969ad24882d0"
    end
    on_intel do
      url "https://github.com/fredgnr/gopls-mcp-proxy/releases/download/v0.9.0/gopls-mcp-proxy_v0.9.0_linux_amd64.tar.gz"
      sha256 "8f4fa751c1201845a33fedfaedb292089f0181ec4c2b8390db6cc45fb57b8402"
    end
  end

  def install
    bin.install "gopls-mcp-proxy"
    doc.install "README.md", "BUILDINFO"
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
