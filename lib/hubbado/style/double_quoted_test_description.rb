# Finds a test description in single quotes: a description is written for a person to read, and
# text for people is in double quotes. A describe that names code, such as '#call', is left alone.
module RuboCop
  module Cop
    module Hubbado
      class DoubleQuotedTestDescription < Base
        extend AutoCorrector

        MSG = "Put a test description in double quotes.".freeze

        PROSE_METHODS = %i[
          context
          it
          specify
          example
          scenario
          feature
          test
          shared_examples
          shared_examples_for
          shared_context
          it_behaves_like
          it_should_behave_like
          include_examples
          include_context
        ].to_set.freeze

        # describe also names code ('#call', 'Users::Invite'), which is not prose
        CODE_OR_PROSE_METHODS = %i[describe].to_set.freeze

        def on_send(node)
          description = node.first_argument
          return unless description&.str_type?
          return unless description.loc.respond_to?(:begin) && description.loc.begin&.source == "'"
          return unless test_description?(node, description)

          add_offense(description) do |corrector|
            corrector.replace(description, description.value.inspect)
          end
        end

        private

        def test_description?(node, description)
          return false unless node.receiver.nil? || node.receiver.const_name == "RSpec"

          return true if PROSE_METHODS.include?(node.method_name)

          CODE_OR_PROSE_METHODS.include?(node.method_name) && description.value.match?(/\s/)
        end
      end
    end
  end
end
