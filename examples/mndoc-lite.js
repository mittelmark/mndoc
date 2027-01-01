// Optional offline highlighting for mndoc. Load with --javascript mndoc-lite.js.
(() => {
    "use strict";
    const python = new Set(("False None True and as assert async await break class " +
        "continue def del elif else except finally for from global if import in is " +
        "lambda nonlocal not or pass raise return try while with yield").split(" "));
    const r = new Set(("if else repeat while function for in next break TRUE FALSE " +
        "NULL Inf NaN NA NA_integer_ NA_real_ NA_complex_ NA_character_").split(" "));

    // Consume comments and quoted regions before looking for words inside them.
    const pyToken = /#[^\r\n]*|(?:[rubf]|br|rb|fr|rf)?("""|'''|"|')|[\p{L}_][\p{L}\p{M}\p{N}_]*|0(?:x[\da-f_]+|o[0-7_]+|b[01_]+)|(?:\d[\d_]*\.?[\d_]*|\.\d[\d_]*)(?:e[+-]?\d+)?j?/giu;
    const rToken = /#[^\r\n]*|r(["']-*[([{])|(["'`])|0x[\da-f]+L?|(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?[Li]?|[\p{L}_.][\p{L}\p{M}\p{N}_.]*/giu;

    function endQuote(text, i, quote, multiline) {
        while (i < text.length) {
            if (text.startsWith(quote, i)) return i + quote.length;
            if (!multiline && /[\r\n]/.test(text[i])) break;
            i += text[i] === "\\" ? 2 : 1;
        }
        return Math.min(i, text.length);
    }

    function highlight(code) {
        const lang = code.className.match(/(?:^|\s)(?:lang(?:uage)?-)?(python|py|r)(?=\s|$)/i);
        if (!lang || code.childElementCount || code.classList.contains("hljs")) return;
        const isR = lang[1].toLowerCase() === "r";
        const words = isR ? r : python;
        const token = isR ? rToken : pyToken;
        const text = code.textContent;
        const result = document.createDocumentFragment();
        let match, start = 0;
        token.lastIndex = 0;
        while ((match = token.exec(text))) {
            const [word, delimiter, simpleQuote] = match;
            const quote = isR ? simpleQuote : delimiter;
            let type;
            if (isR && delimiter) {
                // R raw literals can contain unescaped quotes, e.g. r"(a"b)".
                const close = { "(": ")", "[": "]", "{": "}" };
                const end = close[delimiter.slice(-1)] + delimiter.slice(1, -1) + delimiter[0];
                const pos = text.indexOf(end, token.lastIndex);
                token.lastIndex = pos < 0 ? text.length : pos + end.length;
                type = "string";
            } else if (quote) {
                token.lastIndex = endQuote(text, token.lastIndex, quote, isR || quote.length === 3);
                type = "string";
            } else if (word[0] === "#") {
                type = "comment";
            } else if (words.has(word)) {
                type = "keyword";
            } else if (/^\.?\d/.test(word)) {
                type = "number";
            } else {
                continue;
            }
            const span = document.createElement("span");
            span.className = "mndoc-" + type;
            span.textContent = text.slice(match.index, token.lastIndex);
            result.append(text.slice(start, match.index), span);
            start = token.lastIndex;
        }
        if (start) {
            result.append(text.slice(start));
            code.replaceChildren(result);
        }
    }

    function init() {
        const style = document.createElement("style");
        style.textContent = `
            pre code .mndoc-keyword { color: var(--mndoc-keyword, #7435ae); font-weight: bold; }
            pre code .mndoc-string  { color: var(--mndoc-string, #006952); }
            pre code .mndoc-number  { color: var(--mndoc-number, #aa4516); }
            pre code .mndoc-comment { color: var(--mndoc-comment, #50657d); font-style: italic; }
        `;
        document.head.append(style);
        document.querySelectorAll("pre > code").forEach(highlight);
    }

    // Editors may reapply the same highlighting after replacing a block's text.
    window.mndocHighlight = highlight;
    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init, {once: true});
    } else {
        init();
    }
})();
