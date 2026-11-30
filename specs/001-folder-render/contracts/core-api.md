# Contract: ViewmasterCore public API (001)

What `ViewmasterApp` calls. Signatures are the shape, not final spelling; names follow the Swift
API Design Guidelines. Every entry gets a `<Source>Spec.swift`.

```swift
// Folder contents
public struct FolderReader { public init(); func entries(in: URL) throws -> [FolderEntry]; func text(of: URL) throws -> String }
public enum FolderListing { static func items(from: [FolderEntry]) -> [FolderItem] }
public struct FolderTree { init(root: URL); func contents(of: URL) -> FolderContents?; func replacingContents(of: URL, with: FolderContents) -> FolderTree }

// Sidebar
public enum Outline {
  static func rows(tree: FolderTree, expanded: Set<URL>) -> [OutlineRow]
  static func clicked(_: URL, state: WindowState, tree: FolderTree) -> WindowState
  static func key(_: OutlineKey, state: WindowState, rows: [OutlineRow]) -> WindowState
  static func foldersToLoad(state: WindowState, tree: FolderTree) -> [URL]
}

// Window
public struct OpenFolders: Codable { func opening(_: URL) -> Self; func closing(_: URL) -> Self; func updating(_: URL, state: WindowState) -> Self }
public struct WindowState: Codable { func reconciled(with: FolderTree) -> WindowState }

// Main pane
public enum PaneContent { page(RenderedPage), folderPlaceholder(...), noPreview(name:), problem(PaneProblem), noFolderOpen }
public enum SelectionPreview { static func content(for: URL?, tree: FolderTree, reader: FolderReader, theme: ThemeFiles) -> PaneContent }

// Rendering
public struct ThemeFiles { init(theme: Theme, directory: URL) throws(PaneProblem) }
public enum MarkdownRenderer { static func html(from: MarkdownSource, settings: RenderSettings) -> String }
public enum PageBuilder { static func page(fragment: String, folder: URL, theme: ThemeFiles) -> RenderedPage }

// Launch and links
public enum LaunchPlan { static func decide(handedIn:previouslyOpen:defaultFolder:defaultFolderExists:) -> LaunchAction }
public enum LinkPolicy { static func action(for: URL, pageURL: URL) -> LinkAction }
```

## Page contract (Core's HTML ↔ App's web view)

- The document defines `window.viewmaster.update(fragmentHTML)`, which replaces `#wrapper`'s
  contents, re-runs highlighting and image notes, and keeps the scroll position.
- The App calls only that function, with `PageBuilder`'s `fragment`, JSON-encoded.
- The document makes no network requests: a CSP in the page. An image that fails to load shows
  a broken-image icon with a hover tooltip of its alt text and `src`.
