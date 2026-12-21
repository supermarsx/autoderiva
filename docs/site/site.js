"use strict";
const query = document.querySelector("#search");
const results = document.querySelector("#results");
const sections = Array.from(document.querySelectorAll("main section"));
query.addEventListener("input", () => {
    const words = query.value.toLowerCase().trim().split(/\s+/).filter(Boolean);
    results.replaceChildren();
    if (!words.length) return;
    for (const section of sections) {
        const heading = section.querySelector("h1, h2");
        if (!words.every(word => section.textContent.toLowerCase().includes(word))) continue;
        const row = document.createElement("li"), link = document.createElement("a");
        link.textContent = heading.textContent;
        link.href = "#" + section.id;
        row.append(link);
        results.append(row);
    }
    if (!results.childElementCount) {
        const row = document.createElement("li");
        row.textContent = "No matching sections.";
        results.append(row);
    }
});
const mode = document.querySelector("#mode"), command = document.querySelector("#command");
const explanation = document.querySelector("#example"), status = document.querySelector("#copy-status");
const modes = {
    preview: ["-DryRun", "Shows the actions a normal run might perform. It does not scan hardware, install drivers, or change settings."],
    config: ["-DryRun -ShowConfig", "Prints effective local configuration. Remote overrides are not fetched. Review output for sensitive paths before sharing it."],
    help: ["-Help", "Prints the local help text without elevation or remote configuration."]
};
function render() {
    const [args, info] = modes[mode.value];
    command.textContent = ".\\scripts\\Install-AutoDeriva.ps1 " + args;
    explanation.textContent = info;
    status.textContent = "";
}
mode.addEventListener("change", render);
document.querySelector("#copy").addEventListener("click", async () => {
    try { await navigator.clipboard.writeText(command.textContent); status.textContent = "Command copied."; }
    catch { status.textContent = "Clipboard unavailable. Select and copy the command above."; }
});
render();
