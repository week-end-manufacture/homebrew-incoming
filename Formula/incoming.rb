class Incoming < Formula
  desc "File organizer and media transcoder"
  homepage "https://github.com/week-end-manufacture/incoming"
  url "https://github.com/week-end-manufacture/incoming/archive/refs/tags/1.0.10.tar.gz"
  version "1.0.10"
  sha256 "8065d6653afd1e2983b5f01c642741d872d5186f2e9243ed3743fab33adc7503"
  license "MIT"

  depends_on "ffmpeg"
  depends_on "handbrake"
  depends_on "imagemagick"
  depends_on "sevenzip"

  def install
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
        ZIP uses macOS's built-in unzip command.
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
