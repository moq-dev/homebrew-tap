class MoqGst < Formula
  desc "GStreamer plugin for publishing and subscribing to Media over QUIC"
  homepage "https://moq.dev"
  version "0.22.3"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "gstreamer"

  on_macos do
    on_arm do
      url "https://github.com/moq-dev/moq/releases/download/moq-gst-v#{version}/moq-gst-v#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "6be91df1c373d8b39529140de1519acb2034d017b7c008ab369e72281213a5a0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/moq-dev/moq/releases/download/moq-gst-v#{version}/moq-gst-v#{version}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ee96f537fad35c6d6a514e1e97e4740e99c37c90e2e87dc6a0a320227f2e0cf7"
    end
    on_intel do
      url "https://github.com/moq-dev/moq/releases/download/moq-gst-v#{version}/moq-gst-v#{version}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c1add9d07df75e6fd75eceb38b219e0989801ccad602e9eccc62d6d8d75b9ea1"
    end
  end

  def install
    plugin = OS.mac? ? "libgstmoq.dylib" : "libgstmoq.so"
    (lib/"gstreamer-1.0").install "lib/gstreamer-1.0/#{plugin}"
  end

  def caveats
    <<~EOS
      The moq GStreamer plugin is installed at:
        #{opt_lib}/gstreamer-1.0/libgstmoq.#{OS.mac? ? "dylib" : "so"}

      For GStreamer to discover it, add this directory to GST_PLUGIN_PATH_1_0:
        export GST_PLUGIN_PATH_1_0="#{opt_lib}/gstreamer-1.0:$GST_PLUGIN_PATH_1_0"

      Then verify with:
        gst-inspect-1.0 moq
    EOS
  end

  # gst-inspect-1.0 hangs at startup inside the test sandbox on a headless Mac, even for
  # --version, so check the plugin links GStreamer rather than loading it. The release
  # build loads it into GStreamer outside the sandbox.
  test do
    plugin = lib/"gstreamer-1.0"/(OS.mac? ? "libgstmoq.dylib" : "libgstmoq.so")
    assert_predicate plugin, :exist?
    linked = plugin.dynamically_linked_libraries.map { |library| File.basename(library) }
    assert linked.any? { |library| library.start_with?("libgstreamer-1.0.") }, linked.join(", ")
  end
end
