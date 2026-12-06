; extends

((_ result: (_) @type.return)
  (#not-kind-eq? @type.return "parameter_list")
  (#set! priority 130))

((_ result: (parameter_list (parameter_declaration type: (_) @type.return)))
  (#set! priority 130))
