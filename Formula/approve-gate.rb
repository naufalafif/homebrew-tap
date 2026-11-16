class ApproveGate < Formula
  desc "Fingerprint approval (Touch ID or phone) for risky CLI commands"
  homepage "https://github.com/naufalafif/approve-gate"
  url "https://github.com/naufalafif/approve-gate.git",
      tag:      "v0.7.1",
      revision: "301d8b972b8f907d61345d918fb8a708d56bb14b"
  version "0.7.1"

  depends_on :macos

  def install
    system "swiftc", "-O", *Dir["mac/*.swift"], "-o", "approve"
    # Hardened runtime: the settings helper only accepts this exact signed build as its caller.
    system "codesign", "--force", "--sign", "-", "--options", "runtime", "approve"
    bin.install "approve"
    (share/"approve-gate").install "mac/rules.example.json"

    cd "menubar" do
      system "swift", "build", "-c", "release", "--disable-sandbox"
    end
    app = share/"approve-gate/Approve Gate Status.app"
    (app/"Contents/MacOS").install "menubar/.build/release/ApproveGateBar"
    (app/"Contents").install "menubar/Info.plist"
    system "codesign", "--force", "--sign", "-", app
  end

  def caveats
    <<~EOS
      Finish (and after every upgrade) with:
        approve setup
      It installs approve root-owned, links the CLIs and opens the menu bar app.
    EOS
  end

  test do
    assert_match "approve #{version}", shell_output("#{bin}/approve --version")
    ENV["APPROVE_NO_FORWARD"] = "1"
    assert_equal "gated\n", shell_output("#{bin}/approve check vault kv put secret/x a=b")
  end
end
