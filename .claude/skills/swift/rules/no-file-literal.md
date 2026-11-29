# no-file-literal

**Don't use `#file`. Use `#fileID` or `#filePath` as appropriate.**

#### Why?

The behavior of the `#file` literal (or macro as of Swift 5.9) has evolved from evaluating to the full source file path (the behavior as of `#filePath`) to a human-readable string containing module and file name (the behavior of `#fileID`). Use the literal (or macro) with the most appropriate behavior for your use case.

[Swift documentation](https://developer.apple.com/documentation/swift/file)

[Swift Evolution Proposal: Concise magic file names](https://github.com/apple/swift-evolution/blob/main/proposals/0274-magic-file.md)
