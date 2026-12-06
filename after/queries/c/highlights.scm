; extends

([
  (function_definition type: (_) @type.return)
  (declaration type: (_) @type.return declarator: (function_declarator))
  (declaration type: (_) @type.return declarator: (pointer_declarator declarator: (function_declarator)))
] (#set! priority 130))
