# Finds a delegate or attr_* call that declares more than one method, so that each method a class
# declares can be found, read and changed on a line of its own
module RuboCop
  module Cop
    module Hubbado
      class OneMethodPerDeclaration < Base
        extend AutoCorrector

        MSG = "Declare one method in each `%<method>s`, on a line of its own.".freeze

        RESTRICT_ON_SEND = %i[delegate attr_reader attr_writer attr_accessor].freeze

        def on_send(node)
          return if node.receiver
          return if node.parent&.send_type?

          names = node.arguments.take_while { |argument| argument.type?(:sym, :str) }
          options = node.arguments.drop(names.size)
          return if names.size < 2
          return unless options.all?(&:hash_type?)

          add_offense(node, message: format(MSG, method: node.method_name)) do |corrector|
            corrector.replace(node, declarations(node, names, options))
          end
        end

        private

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
