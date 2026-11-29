class Sortes < Formula
  desc "Question banks in Typst, sampled into exams with balanced versions"
  homepage "https://sortes.kristia.de"
  url "https://github.com/wiseodd/sortes/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "d5ef5cfac771761606b06b61649eb790e86f8611434ff9963a74f44ebb15db02"
  license "MIT"
  head "https://github.com/wiseodd/sortes.git", branch: "main"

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
