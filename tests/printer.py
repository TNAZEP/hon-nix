"""Check printer provisioning with inert CUPS commands; never submit a print job."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

with tempfile.TemporaryDirectory(prefix="printer-test-") as directory:
    root = Path(directory)
    bindir = root / "bin"
    bindir.mkdir()
    log = root / "calls.jsonl"
    fixture = bindir / "fixture"
    fixture.write_text("#!" + sys.executable + "\n" + '''
import json, os, pathlib, sys
name = pathlib.Path(sys.argv[0]).name
with open(os.environ["TEST_LOG"], "a") as output:
    output.write(json.dumps([name, *sys.argv[1:]]) + "\\n")
if name == "lpstat":
    if os.environ["TEST_EXISTS"] != "1": sys.exit(1)
    print("device for Brother_DCP_J4250N: " + os.environ["PRINTER_URI"])
if name == "ipptool" and os.environ["TEST_ONLINE"] != "1": sys.exit(1)
if name == "lpadmin" and os.environ["TEST_REJECT"] == "1": sys.exit(7)
''')
    fixture.chmod(0o755)
    for name in ["lpstat", "ipptool", "lpadmin"]:
        (bindir / name).symlink_to(fixture)

    def run(exists=False, online=True, reject=False):
        log.write_text("")
        env = dict(os.environ, PATH=str(bindir) + ":" + os.environ["PATH"],
                   TEST_LOG=str(log), TEST_EXISTS=str(int(exists)),
                   TEST_ONLINE=str(int(online)), TEST_REJECT=str(int(reject)),
                   PRINTER_QUEUE="Brother_DCP_J4250N",
                   PRINTER_URI="ipp://192.168.10.175/ipp/print",
                   PRINTER_IPP_TEST="/inert/get-printer-attributes.test")
        result = subprocess.run(["bash", sys.argv[1]], env=env, capture_output=True, text=True)
        return result, [json.loads(line) for line in log.read_text().splitlines()]

    result, calls = run(online=False)
    assert result.returncode == 0, result.stderr
    assert not any(call[0] == "lpadmin" for call in calls), calls
    assert "retry" in result.stdout
    result, calls = run(exists=True, online=False)
    assert result.returncode == 0, result.stderr
    assert [call[0] for call in calls] == ["lpstat"], calls
    result, calls = run()
    assert result.returncode == 0, result.stderr
    assert [call[0] for call in calls] == ["lpstat", "ipptool", "lpadmin", "lpadmin"], calls
    assert calls[-2] == ["lpadmin", "-p", "Brother_DCP_J4250N", "-E", "-v",
                         "ipp://192.168.10.175/ipp/print", "-m", "everywhere",
                         "-D", "Brother DCP-J4250N", "-o", "printer-is-shared=false"]
    assert calls[-1] == ["lpadmin", "-d", "Brother_DCP_J4250N"]
    result, calls = run(reject=True)
    assert result.returncode == 7
    assert not any(call[1:2] == ["-d"] for call in calls), calls
print("Printer checks passed: offline retry, existing queue, driverless setup, default selection, setup failure")
