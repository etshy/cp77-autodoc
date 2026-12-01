// DEV ONLY: never in the release zip.
// Global module so the native binds. Log.reds calls AutodocDevSink when
// the Autodoc.Dev module exists (dev build), so lines reach the CET console.
native func LogChannel(channel: CName, text: script_ref<String>);

public func AutodocDevSink(line: String) -> Void {
  LogChannel(n"DEBUG", line);
}
