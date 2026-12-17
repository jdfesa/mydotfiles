// Two things KWin lacks: following a window to the desktop it is sent to, and
// stepping only through the desktops with windows. The keys are assigned by
// os/linux/kde/apply-shortcuts.sh.
function step(offset) {
    const windows = workspace.windowList().filter(w => w.normalWindow && !w.skipTaskbar && !w.onAllDesktops);
    const current = workspace.currentDesktop;
    const occupied = workspace.desktops.filter(d => d === current || windows.some(w => w.desktops.includes(d)));
    workspace.currentDesktop = occupied[(occupied.indexOf(current) + offset + occupied.length) % occupied.length];
}

registerShortcut("Next Occupied Desktop", "Next Occupied Desktop", "", () => step(1));
registerShortcut("Previous Occupied Desktop", "Previous Occupied Desktop", "", () => step(-1));

for (let n = 1; n <= 9; n++) {
    registerShortcut(`Take Window to Desktop ${n}`, `Take Window to Desktop ${n}`, "", () => {
        const window = workspace.activeWindow;
        const desktop = workspace.desktops[n - 1];
        if (!window || window.specialWindow || !desktop)
            return;
        window.desktops = [desktop];
        workspace.currentDesktop = desktop;
        workspace.activeWindow = window;
    });
}
