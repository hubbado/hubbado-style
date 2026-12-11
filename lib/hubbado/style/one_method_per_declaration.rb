# Finds a delegate or attr_* call that declares more than one method, so that each method a class
# declares can be found, read and changed on a line of its own
module RuboCop
  module Cop
    module Hubbado
      class OneMethodPerDeclaration < Base
        extend AutoCorrector

        MSG = "Declare one method in each `%<method>s`, on a line of its own.".freeze

        RESTRICT_ON_SEND = %i[delegate attr_reader attr_writer attr_accessor].freeze

        # Where a call stands as a statement of its own, so that statements can take its place
        STATEMENT_PARENTS = %i[begin kwbegin class module sclass block].freeze

        def on_send(node)
          return if node.receiver
          return unless statement?(node)

          names = node.arguments.take_while { |argument| argument.type?(:sym, :str) }
          options = node.arguments.drop(names.size)
          return if names.size < 2
          return unless options.all?(&:hash_type?)

          add_offense(node, message: format(MSG, method: node.method_name)) do |corrector|
            # The declarations are written again from their arguments, which would lose a comment
            next if processed_source.contains_comment?(node.source_range)

            corrector.replace(node, declarations(node, names, options))
          end
        end

        private

        def statement?(node)
          node.parent.nil? || node.parent.type?(*STATEMENT_PARENTS)
        end

        def declarations(node, names, options)
          indentation = "\n#{' ' * node.loc.column}"
          option_source = options.flat_map { |option| option.children.map(&:source) }

          names
            .map { |name| [node.method_name, [name.source, *option_source].join(', ')].join(' ') }
            .join(indentation)
        end
      end
    end
  end
end
