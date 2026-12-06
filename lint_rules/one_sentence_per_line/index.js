"use strict";

const PERIOD = "．";
const HORIZONTAL_WHITESPACE = /[ \t　]/;

const collectStrNodes = (node, acc) => {
  if (node.type === "Str") acc.push(node);
  (node.children || []).forEach((child) => collectStrNodes(child, acc));
  return acc;
};

const leadingIndent = (source, position) => {
  const lineStart = source.lastIndexOf("\n", position - 1) + 1;
  const match = /^[ \t]*/.exec(source.slice(lineStart));
  return match ? match[0] : "";
};

const lineEndingAt = (source, position) => {
  const newline = source.indexOf("\n", position);
  if (newline === -1) return "\n";
  return newline > 0 && source[newline - 1] === "\r" ? "\r\n" : "\n";
};

const trailingHorizontalWhitespaceEnd = (source, position) => {
  let end = position;
  while (end < source.length && HORIZONTAL_WHITESPACE.test(source[end])) end++;
  return end;
};

const reporter = (context) => {
  const { Syntax, RuleError, report, getSource, fixer } = context;
  return {
    [Syntax.Document]: (node) => {
      const source = getSource(node);
      const strNodes = collectStrNodes(node, []);
      const inStr = (position) =>
        strNodes.some((str) => str.range[0] <= position && position < str.range[1]);

      const periodsByLine = new Map();
      let line = 1;
      for (let i = 0; i < source.length; i++) {
        if (source[i] === "\n") {
          line++;
          continue;
        }
        if (source[i] !== PERIOD || !inStr(i)) continue;
        if (!periodsByLine.has(line)) periodsByLine.set(line, []);
        periodsByLine.get(line).push(i);
      }

      periodsByLine.forEach((positions) => {
        positions.slice(0, -1).forEach((position) => {
          const indent = leadingIndent(source, position);
          const lineEnding = lineEndingAt(source, position);
          const end = trailingHorizontalWhitespaceEnd(source, position + 1);
          report(
            node,
            new RuleError("1行に複数の文を書かない", {
              index: position,
              fix: fixer.replaceTextRange([position + 1, end], `${lineEnding}${indent}`),
            })
          );
        });
      });
    },
  };
};

module.exports = { linter: reporter, fixer: reporter };
