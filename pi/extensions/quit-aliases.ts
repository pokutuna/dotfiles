// `/quit`, `/exit`, `quit`, `exit` のいずれかだけを入力したときに pi を終了する。
// 入力全体との完全一致だけを見るので、`exit the loop` のような文では終了しない。
// pi は入力を trim してから拡張に渡すため、前後の空白は区別できない。
// `/quit` は pi の組み込みコマンドが先に処理するが、一覧の見通しのために含めておく。
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const QUIT_WORDS = new Set(["/quit", "/exit", "quit", "exit"]);

export default function (pi: ExtensionAPI) {
  pi.on("input", async (event, ctx) => {
    if (event.source !== "interactive") return { action: "continue" };
    if (event.images?.length) return { action: "continue" };
    if (!QUIT_WORDS.has(event.text)) return { action: "continue" };
    ctx.shutdown();
    return { action: "handled" };
  });
}
