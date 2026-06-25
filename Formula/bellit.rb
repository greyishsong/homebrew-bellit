class Bellit < Formula
  desc "Cross-platform CLI tool for sending desktop notifications"
  homepage "https://github.com/greyishsong/bellit"
  url "https://github.com/greyishsong/bellit/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "683621f30299ad8ef9c7c7e79264cf4f4a2e9188a88b9187e9e37644ced91b12"
  license "GPL-2.0-only"

  bottle do
    root_url "https://github.com/greyishsong/homebrew-bellit/releases/download/bellit-1.1.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "3023578beb3bab4c36aa87dc7e42e6105ce65ed78773fa5d5168d32f3373f23a"
    sha256 cellar: :any,                 x86_64_linux: "8168d9e021b34b68bf50aedc132b26e125fdf91804e792100b6819077570e28e"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "ninja" => :build

  resource "cxxopts" do
    url "https://github.com/jarro2783/cxxopts/archive/b6135315a54deb2b556219906eda8346f69bf703.tar.gz"
    sha256 "20be998933ca6365a34576e85039b98e788fc1516ee427fadc3839fb216554ab"
  end

  resource "tiny-process-library" do
    url "https://gitlab.com/eidheim/tiny-process-library/-/archive/8bbb5a211c5c9df8ee69301da9d22fb977b27dc1/tiny-process-library-8bbb5a211c5c9df8ee69301da9d22fb977b27dc1.tar.gz"
    sha256 "0ff45f47da95f1c36ce5e1e91342285301bf339150b34c3c5964687117ef01e5"
  end

  def install
    resources.each do |r|
      r.stage buildpath/"vendor"/r.name
    end

    llvm = Formula["llvm"]
    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja",
                    "-DCMAKE_BUILD_TYPE=Release",
                    "-DCMAKE_C_COMPILER=#{llvm.opt_bin}/clang",
                    "-DCMAKE_CXX_COMPILER=#{llvm.opt_bin}/clang++",
                    "-DFETCHCONTENT_SOURCE_DIR_CXXOPTS=#{buildpath}/vendor/cxxopts",
                    "-DFETCHCONTENT_SOURCE_DIR_TINY-PROCESS-LIBRARY=#{buildpath}/vendor/tiny-process-library"
    system "cmake", "--build", "build"

    bin.install "build/bellit"
  end

  def caveats
    return unless OS.linux?

    <<~EOS
      Native desktop notifications require notify-send, usually provided by your distribution's libnotify package.
    EOS
  end

  test do
    assert_match "Notify the user instantly", shell_output("#{bin}/bellit --help")
  end
end
