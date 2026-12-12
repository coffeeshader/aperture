const outerGap = Number(readConfig("outerGap", 12));
const innerGap = Number(readConfig("innerGap", 8));
const tiledDesktops = new RegExp("^" + readConfig("tiledDesktops", "[1-8]") + "$");

function isTile(w) {
    return w && w.normalWindow && w.keepBelow && !w.minimized && !w.fullScreen &&
        !w.transient && w.desktops.length === 1 && tiledDesktops.test(w.desktops[0].name);
}

function setHalfWidth(w) {
    const frame = w.frameGeometry;
    const target = workspace.clientArea(KWin.PlacementArea, w.output, w.desktops[0]);
    const width = Math.floor((target.width - 2 * outerGap - innerGap) / 2);
    if (Math.round(frame.width) === width) return true;
    target.x = frame.x;
    target.y = frame.y;
    target.width = width;
    target.height = frame.height;
    w.frameGeometry = target;
    return false;
}

const pending = new Map();
const timer = new QTimer();
timer.singleShot = true;

function scheduleNext() {
    let soonest = Infinity;
    for (const state of pending.values()) {
        if (state.nextAt < soonest) soonest = state.nextAt;
    }
    if (soonest === Infinity) {
        timer.stop();
    } else {
        timer.start(Math.max(0, soonest - Date.now()));
    }
}

function finish(w) {
    const state = pending.get(w);
    if (!state) return;
    w.interactiveMoveResizeStarted.disconnect(state.cancel);
    pending.delete(w);
    if (pending.size === 0) timer.stop();
}

timer.timeout.connect(() => {
    const now = Date.now();
    for (const [w, state] of Array.from(pending.entries())) {
        if (state.nextAt > now) continue;
        if (isTile(w) && w.resizeable) {
            const matches = setHalfWidth(w);
            if (matches && state.confirmed) {
                finish(w);
                continue;
            }
            state.confirmed = matches;
        }
        if (++state.attempts >= 4) {
            finish(w);
        } else {
            state.nextAt = now + 40 * state.attempts;
        }
    }
    scheduleNext();
});

function sizeNewWindow(w) {
    if (!w.normalWindow || w.transient || pending.has(w)) return;
    const cancel = () => finish(w);
    pending.set(w, { attempts: 0, confirmed: false, nextAt: Date.now() + 16, cancel });
    w.interactiveMoveResizeStarted.connect(cancel);
    scheduleNext();
}

workspace.windowAdded.connect(sizeNewWindow);
workspace.windowRemoved.connect(finish);

function focusVertical(direction) {
    const active = workspace.activeWindow;
    if (isTile(active)) {
        const a = active.frameGeometry;
        let nearest = null;
        let distance = Infinity;
        for (const w of workspace.windowList()) {
            if (w === active || !isTile(w) || w.output !== active.output) continue;
            if (w.desktops[0] !== workspace.currentDesktop) continue;
            if (w.activities.length && !w.activities.includes(workspace.currentActivity)) continue;
            const b = w.frameGeometry;
            if (Math.abs(b.x - a.x) > innerGap) continue;
            const gap = direction > 0 ? b.y - (a.y + a.height) : a.y - (b.y + b.height);
            if (gap >= 0 && gap < distance) {
                nearest = w;
                distance = gap;
            }
        }
        if (nearest) {
            workspace.activeWindow = nearest;
            return;
        }
    }
    const desktops = workspace.desktops;
    const next = desktops[desktops.indexOf(workspace.currentDesktop) + direction];
    if (next) workspace.currentDesktop = next;
}

registerShortcut("focus-down-or-desktop", "Focus window down or next desktop", "Meta+J", () => focusVertical(1));
registerShortcut("focus-up-or-desktop", "Focus window up or previous desktop", "Meta+K", () => focusVertical(-1));
