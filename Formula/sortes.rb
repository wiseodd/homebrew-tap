class Sortes < Formula
  desc "Question banks in Typst, sampled into exams with balanced versions"
  homepage "https://sortes.kristia.de"
  url "https://github.com/wiseodd/sortes/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "3da96e4e7ddc8bb1366272f6874d54876ca1580aecf611a08cc5662a90ec3d58"
  license "MIT"
  head "https://github.com/wiseodd/sortes.git", branch: "main"

  bottle do
    root_url "https://github.com/wiseodd/homebrew-tap/releases/download/sortes-0.1.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8d8071794c7f6683d28e9c79752180a6aee6b3b472c46602eb0695ca33a76e8e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b76f2f58ab198fe516db06a0af94d4aa5807864724fc7c91072b43bce3e4a837"
    sha256 cellar: :any,                 arm64_linux:   "1c2d1239728e39d24bfa95d7c1d3582a9ecc2936a290d0437065482eeae3c802"
    sha256 cellar: :any,                 x86_64_linux:  "06efdc91dc16765de6e7a82e2ab2503b6f72cc41d71b381a0a4a7f5099794ca3"
  end

  depends_on "rust" => :build
  depends_on "typst"

  on_macos do
    depends_on arch: :arm64
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "sortes #{version}", shell_output("#{bin}/sortes --version")

    system bin/"sortes", "init", "exams"
    cd "exams" do
      system bin/"sortes", "term", "W2027"

      # The bank's first line imports the Typst package that `sortes init` installed.
      import = File.readlines("bank.typ").first
      (testpath/"exams/W2027/quiz.typ").write <<~TYPST
        #{import}
        #show: sortes.with(
          bank: include "../bank.typ",
          lock: json("sortes.lock"),
          title: "Quiz",
          versions: 2,
        )

        #draw(<regression>, 3)
      TYPST

      system bin/"sortes", "build", "W2027/quiz.typ", "--seed", "1"
    end

    assert_path_exists testpath/"exams/W2027/PDFs/quiz-A.pdf"
    assert_path_exists testpath/"exams/W2027/PDFs/quiz-B-sol.pdf"
  end
end
