#!/usr/bin/env python3
"""Runs the tests scripts/test has built, the ones that use a window split over several processes.

Those tests take turns within a process, since there's one app, one mouse and one keyboard in each, so
in a single process they'd use one core and most of the time. Core's tests, and the release tool's,
run in parallel by themselves and finish in under a second.

Every result shows as it happens. A run that goes quiet is stopped, and names the test it was on
(Ken, 2026-12-27: "tests can't take this long going forward"). A run counts only if every test in it
ran: AppKit can end a test process early in a way that looks like success (#128).

Usage: run-tests.py <products folder> [--filter <pattern>] [--quiet]
"""
import argparse
import glob
import os
import pty
import re
import select
import signal
import subprocess
import sys
import time

APP = "ViewmasterAppTests."

# Seconds without a result, and in all, after which a process is stopped. GitHub's Mac takes several times as
# long over each window test, so it gets longer in all (Ken, 2026-12-28); a stuck test is still stopped as soon.
QUIET_LIMIT = 30
LIMIT = 240 if os.environ.get("GITHUB_ACTIONS") == "true" else 120


def developer(path):
    root = subprocess.run(["xcode-select", "-p"], capture_output=True, text=True, check=True).stdout.strip()
    return os.path.join(root, path)


def helper():
    swift = subprocess.run(["xcrun", "-f", "swift"], capture_output=True, text=True, check=True).stdout.strip()
    return os.path.join(os.path.dirname(swift), "../libexec/swift/pm/swiftpm-testing-helper")


def environment():
    """What `swift test` sets: where a full Xcode keeps Swift Testing."""
    platform = "Platforms/MacOSX.platform/Developer"
    return dict(
        os.environ,
        DYLD_FRAMEWORK_PATH=developer(f"{platform}/Library/Frameworks"),
        DYLD_LIBRARY_PATH=developer(f"{platform}/usr/lib"),
    )


def command(binary):
    return [helper(), "--test-bundle-path", binary, binary, "--testing-library", "swift-testing"]


def tests_in(binary):
    listed = subprocess.run([*command(binary), "--list-tests"], capture_output=True, text=True, env=environment())
    if listed.returncode:
        sys.exit(f"error: couldn't list the tests in {binary}\n{listed.stderr}")
    return [line for line in listed.stdout.splitlines() if re.match(r"\w+Tests\.", line)]


def suite(test):
    return re.split(r"[./]", test)[1]


def split(tests, count):
    """The tests in `count` groups of about the same size, each suite whole."""
    suites = {}
    for test in tests:
        suites.setdefault(suite(test), []).append(test)
    groups = [[] for _ in range(min(count, len(suites)))]
    for members in sorted(suites.values(), key=len, reverse=True):
        min(groups, key=len).extend(members)
    return groups


def pattern(tests):
    """A filter for the suites these tests are in."""
    names = sorted({re.match(r"\w+\.[^/]+", test)[0] for test in tests})
    return "^(" + "|".join(re.escape(name) for name in names) + ")(/|$)"


class Run:
    """One test process, on a terminal of its own so that its results aren't held back."""

    def __init__(self, name, binary, chosen, expected):
        self.name, self.expected = name, expected
        self.output, self.turns, self.problem = "", [], None
        self.started = self.heard = time.time()
        self.terminal, other = pty.openpty()
        self.process = subprocess.Popen(
            [*command(binary), "--filter", chosen], stdin=other, stdout=other, stderr=other, env=environment()
        )
        os.close(other)

    def read(self):
        """The whole lines that have come since the last read; None at the end."""
        try:
            data = os.read(self.terminal, 65536)
        except OSError:
            data = b""
        if not data:
            return None
        self.heard = time.time()
        before, self.output = self.output.count("\n"), self.output + self.clean(data)
        lines = self.output.split("\n")[before:-1]
        for line in lines:
            if line.startswith("Turn: "):
                self.turns.append((line[len("Turn: "):], self.heard))
        return [line for line in lines if not line.startswith("Turn: ")]

    @staticmethod
    def clean(data):
        return re.sub(r"\x1b\[[0-9;]*m", "", data.decode(errors="replace")).replace("\r", "")

    def stop_if_stuck(self):
        now = time.time()
        if now - self.heard > QUIET_LIMIT or now - self.started > LIMIT:
            self.problem = f"stopped after {now - self.started:.0f} seconds"
            self.process.send_signal(signal.SIGKILL)

    def slowest(self):
        """The window tests that took longest, each from its turn to the next one's."""
        ends = [start for _, start in self.turns[1:]] + [time.time()]
        took = [(end - start, name) for (name, start), end in zip(self.turns, ends)]
        return ", ".join(f"{name} {seconds:.1f} s" for seconds, name in sorted(took, reverse=True)[:5])

    def finish(self):
        code = self.process.wait()
        os.close(self.terminal)
        summary = re.search(r"Test run with (\d+) tests? .*", self.output)
        ran = int(summary[1]) if summary else 0
        if not self.problem and code:
            self.problem = "failed" if summary else f"ended early, with code {code}"
        if not self.problem and ran != self.expected:
            self.problem = f"ran {ran} of its {self.expected} tests"
        if self.problem and not summary and self.turns:
            self.problem += f", during {self.turns[-1][0]}"
        print(f"{'✘' if self.problem else '✔'} {self.name}: {self.problem or f'{ran} tests'}"
              f" in {time.time() - self.started:.1f} seconds", flush=True)
        if self.turns:
            print(f"  Slowest: {self.slowest()}", flush=True)


def plan(products, chosen):
    """What to run: a name, the binary, a filter and how many tests that is, for each process."""
    # One for each core, up to four: the window tests spend much of their time waiting. GitHub's Mac has three.
    processes = min(4, os.cpu_count() or 1)
    for bundle in sorted(glob.glob(os.path.join(products, "*.xctest"))):
        binary = os.path.join(bundle, "Contents/MacOS", os.path.splitext(os.path.basename(bundle))[0])
        tests = tests_in(binary)
        if chosen:
            tests = [test for test in tests if re.search(chosen, test)]
            if tests:
                yield "Chosen tests", binary, chosen, len(tests)
            continue
        app = [test for test in tests if test.startswith(APP)]
        others = [test for test in tests if not test.startswith(APP)]
        for module in sorted({test.split(".")[0] for test in others}):
            yield module, binary, rf"^{module}\.", sum(test.startswith(module + ".") for test in others)
        for at, group in enumerate(split(app, processes)) if app else []:
            yield f"ViewmasterAppTests, part {at + 1}", binary, pattern(group), len(group)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("products")
    parser.add_argument("--filter")
    parser.add_argument("--quiet", action="store_true")
    options = parser.parse_args()

    runs = [Run(*item) for item in plan(options.products, options.filter)]
    if not runs:
        sys.exit("error: there are no tests to run")

    going = {run.terminal: run for run in runs}
    while going:
        for terminal in select.select(list(going), [], [], 1)[0]:
            run = going[terminal]
            lines = run.read()
            if lines is None:
                del going[terminal]
                run.finish()
                continue
            for line in lines:
                passed = re.match(r"✔ Test (?!run)", line)
                failed = re.match(r"✘ Test (?!run)|↳ (?!Testing Library|Target Platform)|.*(Fatal error|error:)", line)
                if failed or (passed and not options.quiet):
                    print(line, flush=True)
        for run in going.values():
            run.stop_if_stuck()

    sys.exit(any(run.problem for run in runs))


main()
