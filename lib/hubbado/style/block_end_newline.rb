# Finds a multiline block whose closing brace or `end` shares a line with its body, except a
# one-liner spec on the subject, `it { is_expected.to ... }`, which reads as one expectation
module RuboCop
  module Cop
    module Hubbado
      class BlockEndNewline < Layout::BlockEndNewline
        def_node_matcher :one_liner_spec_on_subject?, <<~PATTERN
          (block (send nil? :it) _ (send (send nil? :is_expected) ...))
        PATTERN

        def on_block(node)
          return if node.braces? && one_liner_spec_on_subject?(node)

          super
        end
      end
    end
  end
end
