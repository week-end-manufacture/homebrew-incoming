class Incoming < Formula
  desc "File organizer and media transcoder"
  homepage "https://github.com/week-end-manufacture/incoming"
  url "https://github.com/week-end-manufacture/incoming/archive/refs/tags/1.2.0.tar.gz"
  sha256 "51e7f76d818fcfb08e711ce31427e6a52ede1ee469f4f7501d8cd682bd12453f"
  license "MIT"

  depends_on "ffmpeg"
  depends_on "handbrake"
  depends_on "imagemagick"
  depends_on "sevenzip"

  uses_from_macos "unzip"

  def install
    # GCC 13 checks return addresses twice when -march=native does not know the
    # CPU (such as Neoverse V3), and the program dies with SIGILL. Converters do
    # the heavy work, so nothing is lost by building for the baseline CPU.
    ENV["HOMEBREW_OPTFLAGS"] = "-march=armv8-a" if OS.linux? && Hardware::CPU.arm?

    cd "src" do
      system "make", "CC=#{ENV.cc}", "CFLAGS=#{ENV.cflags}"
      bin.install "incoming"
    end

    (share/"incoming").install "src/config"
  end

  def caveats
    <<~EOS
      incoming reads its configuration from:
        ~/.config/incoming/settings.json

      Example configuration files were installed to:
        #{share}/incoming/config

      Copy and edit them before the first run:
        mkdir -p ~/.config/incoming
        cp -R #{share}/incoming/config/* ~/.config/incoming/

      Archive support:
        ZIP uses the unzip command (built into macOS, a dependency on Linux).
        7z files use the sevenzip formula (official 7-Zip).
        RAR extraction requires an `unrar` executable installed separately.
    EOS
  end

  test do
    assert_match "incoming version #{version}", shell_output("#{bin}/incoming --version")

    # A real run with the shipped example settings: plain files are copied
    # with their folders kept, and nothing needs a converter.
    (testpath/".config/incoming/preset").mkpath
    cp share/"incoming/config/settings.json", testpath/".config/incoming/settings.json"
    cp share/"incoming/config/preset/preset.json", testpath/".config/incoming/preset/preset.json"
    (testpath/"in/sub").mkpath
    (testpath/"in/sub/note.txt").write "hello"
    system bin/"incoming", "-i", testpath/"in", "-o", testpath/"out"
    assert_equal "hello", (testpath/"out/sub/note.txt").read
    assert_path_exists testpath/"in/sub/note.txt"
  end
end
