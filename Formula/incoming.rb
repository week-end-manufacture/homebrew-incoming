class Incoming < Formula
  desc "File organizer and media transcoder"
  homepage "https://github.com/week-end-manufacture/incoming"
  url "https://github.com/week-end-manufacture/incoming/archive/refs/tags/1.3.0.tar.gz"
  sha256 "53969385e1f16d66fa05b152ccc97f872bd6cf7cd62339d62ecca87a8773ebfe"
  license "MIT"

  depends_on "ffmpeg"
  depends_on "handbrake"
  depends_on "imagemagick"
  depends_on "sevenzip"

  uses_from_macos "unzip"

  def install
    # GCC's `-march=native` plus the shim's `-mbranch-protection=standard` emits
    # an extra pointer authentication check and crashes with SIGILL on Neoverse V3
    if OS.linux? && Hardware::CPU.arm?
      ENV["HOMEBREW_OPTFLAGS"] = Hardware::CPU.optimization_flags.fetch(Hardware.oldest_cpu)
    end

    system "make", "-C", "src", "install", "PREFIX=#{prefix}", "CC=#{ENV.cc}", "CFLAGS=#{ENV.cflags}"
  end

  def caveats
    <<~EOS
      incoming runs with its default settings. To change them, copy them first:
        mkdir -p ~/.config/incoming
        cp -Rn #{opt_pkgshare}/config/* ~/.config/incoming/

      RAR extraction requires an `unrar` executable installed separately.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/incoming --version")

    (testpath/"in/sub/note.txt").write "hello"
    cp test_fixtures("test.png"), testpath/"in/image.png"

    system bin/"incoming", "-i", testpath/"in", "-o", testpath/"out"
    assert_equal "hello", (testpath/"out/sub/note.txt").read
    assert_equal "\xFF\xD8\xFF".b, (testpath/"out/image.jpg").binread(3)
  end
end
