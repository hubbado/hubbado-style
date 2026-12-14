# Loads the Hubbado cops that default.yml enables, for a RuboCop run that inherits it
require "rubocop"

require "hubbado/style/block_end_newline"
require "hubbado/style/unused_method_argument"
require "hubbado/style/multiline_method_argument_line_breaks"
require "hubbado/style/multiline_interpolation"
require "hubbado/style/one_method_per_declaration"
require "hubbado/style/delegation_with_options"
require "hubbado/style/double_quoted_test_description"
