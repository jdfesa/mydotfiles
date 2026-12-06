ObjC.import("AppKit");

function run(argv) {
  const workspace = $.NSWorkspace.sharedWorkspace;
  const apps = workspace.runningApplications;
  for (let i = 0; i < apps.count; i++) {
    const app = apps.objectAtIndex(i);
    if (ObjC.unwrap(app.localizedName) !== argv[0]) continue;

    const bundle = app.bundleIdentifier;
    if (!bundle.isNil() && !workspace.URLForApplicationWithBundleIdentifier(bundle).isNil()) {
      return ObjC.unwrap(bundle);
    }
    break;
  }
  return "-";
}
