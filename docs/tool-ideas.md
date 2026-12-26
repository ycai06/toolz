# Tool ideas for Toolz

These are proposals. The order favors everyday tasks that work locally and can share one implementation across desktop platforms.

## First three

### 1. Batch Rename

Preview old and new filenames side by side. Combine search and replace, numbering, date prefixes and extension changes. Flag collisions before applying anything. Allow undo only when the files still match the recorded operation.

Auto Sorter already moves files into folders. Rename would keep them in place. Start with one folder and test case-only changes, two files swapping names, and interrupted jobs.

### 2. Compare Text

Paste two versions of a file and jump between changes. Offer side-by-side and unified views, an ignore-whitespace switch and a button to copy the diff. Let the JSON formatter normalize indentation before comparing configuration files.

Keep comparisons local. Show a warning before processing very large inputs. Cover Unicode text, mixed line endings and missing final newlines.

### 3. Photo Privacy

Show which metadata a photo contains before sharing. Export a clean copy, preserving the displayed orientation. Reopen the exported file to check for GPS, camera serial number and embedded thumbnail fields. Explain that visible details in the image remain.

Start with JPEG. Integrate with Image info and offer the exported copy directly to Phone transfer.

## Other candidates

| Tool | First useful version | Existing feature to build on |
| --- | --- | --- |
| File verification | Compare a pasted SHA-256 checksum or verify an entire download manifest | Duplicate finder and file selection |
| PDF organizer | Merge PDFs, reorder pages and extract ranges into a new file | Documents & PDF |
| Video contact sheet | Choose a grid, sample frames, add timestamps and export one image | Video frame and FFmpeg |
| Subtitle sync | Shift SRT or VTT timestamps, preview two cues and save a copy | Existing media preview |
| CSV inspector | Detect delimiters, flag uneven rows and export selected columns as JSON | JSON formatter |
| QR reader | Decode a screenshot or image and preview the destination before opening | QR creator and screenshot tools |
| Image comparison | Align two images, drag a divider and highlight changed pixels | Image preview and pixel sampling |
| Folder comparison | Show missing and changed files across two folders without modifying them | File scanning and duplicate detection |
| Saved workflows | Save a sequence such as resize, compress and export with a size limit | Conversion engine and output library |

For each tool, keep the original input intact by default, expose failures per file and include English and Czech labels. Test the shared implementation before adding platform-specific UI.
