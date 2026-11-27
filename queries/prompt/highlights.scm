; inherits: markdown

; Beats markdown's priority-90 raw-block tint; injected markdown captures (100) still win.
(fenced_code_block
  (info_string
    (language) @_lang)
  (code_fence_content) @prompt.fence
  (#any-of? @_lang "markdown" "md" "prompt")
  (#set! priority 95))
