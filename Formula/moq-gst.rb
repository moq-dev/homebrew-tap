class MoqGst < Formula
  desc "GStreamer plugin for publishing and subscribing to Media over QUIC"
  homepage "https://moq.dev"
  version "0.22.0"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "gstreamer"

  on_macos do
    on_arm do
      url "https://github.com/moq-dev/moq/releases/download/moq-gst-v#{version}/moq-gst-v#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "3faaee7b5976b3f092f5eaf92fb32e7fa05e292ada8955f6308b846c81874bb4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/moq-dev/moq/releases/download/moq-gst-v#{version}/moq-gst-v#{version}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ae7dc36caa072e46bbf37b7cae95cd488bd578cc6a07e47af258704d7d03b136"
    end
    on_intel do
      url "https://github.com/moq-dev/moq/releases/download/moq-gst-v#{version}/moq-gst-v#{version}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "70fd78ea93466a0c9be8ed2b8777e19f82a263153f86d2ba0a4efa30852d1c94"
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
