# Data model: PDF files

Nothing new is stored but the thumbnails choice and a page number in the place.

| Value | Where | What it holds | Rules |
|---|---|---|---|
| `PageContents.pdf` | Core | version, bytes, password if it took one | Same version: nothing to do. Another: load, keeping the place |
| `PDFFile` | Core | what the bytes are | damaged, locked, or readable with a page count; a wrong password is locked |
| `PDFPlace` | Core | page, from 0; points down from the page's top, and across | Past the last page: the last page's top. Less than nothing: the first page's |
| `PagePosition` | Core | `scrolled(PageOffset)` or `inPDF(PDFPlace)` | Replaces the offset in `PagePlace`, `PageStart` and `Trail.Stop` |
| `PagePlace` | stored | as now, with an optional `page` | Without `page` it's a scrolled place, as stored before |
| `Zoom` | stored | `automatic`, `fit` or a percentage | `PictureZoom` renamed; stored the same way. A PDF uses `automatic` for filling the width, never `fit` |
| `WindowState.showsThumbnails` | stored | true or nothing | Hidden when absent. Goes with the selection, as the zoom does; `Trail.Stop` keeps it for Back |
| `PaneContent.locked` | Core | the file's name, and whether the last password was wrong | Neither a page nor a problem. Never holds the password |
| `PDFPasswords` | App, memory | password by file | Gone when he quits. Never logged, stored or shown |
| `TextMatch` | Core | page and range | In reading order. Never crosses a page |

## What happens to a PDF that's showing

| Event | Then |
|---|---|
| Saved again, readable | The new version, at the same place |
| Saved again, can't be read | Stays up to 3 seconds, then the problem |
| Saved again with a new password | Asks for it |
| Deleted or moved away | As for any file now |
| Another file picked | Zoom, place and thumbnails go with it; Back brings them back |
