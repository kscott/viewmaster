import Foundation

/// `viewmaster-release`: runs `ReleaseTool` on the command's arguments and prints what it says.
let result = ReleaseTool.run(Array(CommandLine.arguments.dropFirst()))
FileHandle.standardOutput.write(Data(result.output.utf8))
FileHandle.standardError.write(Data(result.errors.utf8))
exit(result.code)
