% ファイル名: myclass.cls
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{myclass}[2025/12/16 My Custom Class]

% 既存のarticleクラスをベースとして読み込む
\LoadClass{article}

% 同じフォルダにある mylib.sty を必須パッケージとして読み込む
\RequirePackage{mylib}

% クラス独自のコマンド定義
\newcommand{\customClassCheck}{%
    \textbf{【Class Check】} myclass.cls is successfully loaded!%
}

\endinput