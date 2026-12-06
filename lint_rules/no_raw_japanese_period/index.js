"use strict";

const replacements = [
  { raw: "。", fixed: "．" },
  { raw: "、", fixed: "，" },
];

const reporter = (context) => {
  const { Syntax, RuleError, report, getSource, fixer } = context;
  return {
    [Syntax.Str]: (node) => {
      const text = getSource(node);
      replacements.forEach(({ raw, fixed }) => {
        let index = text.indexOf(raw);
        while (index !== -1) {
          report(
            node,
            new RuleError(`生の「${raw}」は使わず「${fixed}」を使う`, {
              index,
              fix: fixer.replaceTextRange([index, index + raw.length], fixed),
            })
          );
          index = text.indexOf(raw, index + raw.length);
        }
      });
    },
  };
};

module.exports = { linter: reporter, fixer: reporter };
