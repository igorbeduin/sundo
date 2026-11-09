# Native image upload through Chrome DevTools (tested 2026-11-06 on #264)

GitHub has no API for issue attachments. The skill uses the owner's logged-in
Chrome through the `chrome-devtools` MCP. Load the tools first with
ToolSearch: `select:mcp__chrome-devtools__list_pages,mcp__chrome-devtools__new_page,mcp__chrome-devtools__navigate_page,mcp__chrome-devtools__take_snapshot,mcp__chrome-devtools__upload_file,mcp__chrome-devtools__evaluate_script,mcp__chrome-devtools__close_page`.

1. Use the run's dedicated tab (opened in preflight). Navigate it to
   `https://github.com/igorbeduin/gabi.archive/issues/N`. Before each action,
   confirm the tab's URL is that issue.
2. Find the comment box: `evaluate_script` scrolls to the "Add a comment"
   heading; then `take_snapshot` (save to a file and grep) and find
   `button "Paste, drop, or click to add files"` and `textbox "Add a comment"`.
   The textarea id is dynamic (`document.querySelector('textarea')`).
3. Upload **one file per call**: `upload_file(uid=<button uid>, filePaths=[<png>])`.
   Several files in one call fail ("Multiple file uploads only work with
   <input type=file multiple>"). The file must sit inside the MCP's
   workspace roots: a path under `~/.cache` fails with "Access denied: path …
   is not within any of the configured workspace roots", so stage the PNGs in
   the session scratchpad (or a folder under the working directory) first.
   The button uid goes stale as the textarea grows: if an upload fails with
   "could not accept the file … did not trigger a file chooser", take a fresh
   snapshot, use the new uid and retry once; still failing → that image is
   pending (SKILL.md step 8.4). After any failure the order of the
   `user-attachments` URLs no longer matches the files: map each URL to its
   file by downloading it with `Authorization: token $(gh auth token)` and
   comparing checksums before writing any body.
4. Wait for the markup, then read it:

   ```js
   async () => { const t = document.querySelector('textarea');
     for (let i = 0; i < 30 && (/Uploading/.test(t.value) ||
       (t.value.match(/user-attachments/g) || []).length < EXPECTED); i++)
       await new Promise(r => setTimeout(r, 1000));
     return t.value; }
   ```

   Each image yields `<img width=… height=… alt="Image" src="https://github.com/user-attachments/assets/<uuid>" />`.
   Rewrite `alt` with a meaningful description before using it.
5. Clear the box without posting (React needs the native setter):

   ```js
   () => { const t = document.querySelector('textarea');
     Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value').set.call(t, '');
     t.dispatchEvent(new Event('input', { bubbles: true })); return t.value; }
   ```

   Verify it returns `""`.
6. Fill the placeholder and PATCH the body:

   ```bash
   python3 -I <skill-dir>/scripts/fill_images.py body.md body-final.md \
     '[["01:10, página Archive, mouse no canto inferior direito:", "<url>", 848, 690, "<alt>"]]'
   gh api -X PATCH repos/igorbeduin/gabi.archive/issues/N -F body=@body-final.md
   ```

   The script refuses a body without exactly one placeholder or without the
   `src=` marker.
7. At the end of the run, close the dedicated tab.

Facts: the attachment URL returns 404 without auth and 200 with
`Authorization: token $(gh auth token)`, so agents with the token can fetch the
images. Uploaded files that end up unused stay on GitHub, unlinked.

Failure signals: title without `igorbeduin/gabi.archive` (logged out), the
upload button missing from the snapshot, no `user-attachments` URL after 30 s,
or the MCP not responding.
