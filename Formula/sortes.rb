class Sortes < Formula
  desc "Question banks in Typst, sampled into exams with balanced versions"
  homepage "https://sortes.kristia.de"
  url "https://github.com/wiseodd/sortes/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "d5ef5cfac771761606b06b61649eb790e86f8611434ff9963a74f44ebb15db02"
  license "MIT"
  head "https://github.com/wiseodd/sortes.git", branch: "main"

  bottle do
    root_url "https://github.com/wiseodd/homebrew-tap/releases/download/sortes-1.0.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "e3a5d912c440a66effbbadb6af25f369499ce97778302e99ae4750387dc0c50d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e6c2461bbd2cc28fbefe1999ca3993ae3861e79dc28b300b209f99e6abeab4d9"
    sha256 cellar: :any,                 arm64_linux:   "b45e0a62fd26252f93f0b9a1f293a91df499df457114bed97db6fc9898832c39"
    sha256 cellar: :any,                 x86_64_linux:  "cd761f6e65ded793e6791b0c9c04e73115685feee952ae0e25f36caa93c5d4c0"
  end

  depends_on "rust" => :build
  depends_on "typst"

  on_macos do
    depends_on arch: :arm64
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"sortes", "completions")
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
