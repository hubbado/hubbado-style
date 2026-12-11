# Finds a delegate with prefix: or allow_nil:, so that the method it declares is written out as a
# one-line method, which a search for its name finds and which says what it calls
module RuboCop
  module Cop
    module Hubbado
      class DelegationWithOptions < Base
        extend AutoCorrector

        MSG = "Write a delegation with `prefix:` or `allow_nil:` as a one-line method.".freeze

        RESTRICT_ON_SEND = %i[delegate].freeze

        # Where a call stands as a statement of its own, so that a method can take its place
        STATEMENT_PARENTS = %i[begin kwbegin class module sclass block].freeze

        OPTIONS = %i[to prefix allow_nil private].freeze

        # Methods that ActiveSupport adds to nil, which RuboCop runs without, so that
        # nil.respond_to? cannot see them
        ACTIVE_SUPPORT_NIL_METHODS = %w[
          acts_like?
          as_json
          blank?
          deep_dup
          duplicable?
          html_safe?
          in?
          instance_values
          instance_variable_names
          presence
          presence_in
          present?
          to_json
          to_param
          to_query
          try
          try!
          with_options
        ].freeze

        METHOD_NAME = /\A[a-z_][a-zA-Z0-9_]*\z/
        VARIABLE = /\A@{1,2}[a-z_][a-zA-Z0-9_]*\z/

        def on_send(node)
          return if node.receiver
          return unless statement?(node)

          names = node.arguments.take_while { |argument| argument.type?(:sym, :str) }
          option_nodes = node.arguments.drop(names.size)
          return if names.empty?
          return unless option_nodes.one? && option_nodes.first.hash_type?

          options = options(option_nodes.first)
          return unless options.key?(:prefix) || options.key?(:allow_nil)

          add_offense(node) do |corrector|
            # Hubbado/OneMethodPerDeclaration splits a list of names first
            next unless names.one?
            # The method is written again from the options, which would lose a comment
            next if processed_source.contains_comment?(node.source_range)

            method = method(names.first.value.to_s, options)
            corrector.replace(node, method) if method
          end
        end

        private

        def statement?(node)
          node.parent.nil? || node.parent.type?(*STATEMENT_PARENTS)
        end

        def options(hash)
          hash.pairs
            .select { |pair| pair.key.sym_type? }
            .to_h { |pair| [pair.key.value, pair.value] }
        end

        # nil where the one-line method would not behave as delegate does
        def method(name, options)
          return unless (options.keys - OPTIONS).empty?
          return if name.end_with?("=")

          allow_nil = literal_boolean(options[:allow_nil])
          private = literal_boolean(options[:private])
          receiver = receiver(options[:to])
          prefix = prefix(options[:prefix], options[:to])
          return if [allow_nil, private, receiver, prefix].any?(:unknown) || receiver.nil?
          # delegate calls a method that nil has on nil, where a safe call gives nil
          return if allow_nil && nil_has?(name)

          method_name = prefix ? "#{prefix}_#{name}" : name
          call = "#{receiver}#{allow_nil ? '&.' : '.'}#{name}(...)"

          "#{'private ' if private}def #{method_name}(...) = #{call}"
        end

        def nil_has?(name)
          nil.respond_to?(name) || ACTIVE_SUPPORT_NIL_METHODS.include?(name)
        end

        def literal_boolean(node)
          return false if node.nil? || node.false_type?
          return true if node.true_type?

          :unknown
        end

        def receiver(node)
          return if node.nil?
          return node.source if node.const_type?
          return :unknown unless node.type?(:sym, :str)

          target = node.value.to_s
          return "self.class" if target == "class"
          return target if target.match?(METHOD_NAME) || target.match?(VARIABLE)

          :unknown
        end

        def prefix(node, target)
          return false if node.nil? || node.false_type?
          return target.value.to_s if node.true_type? && target&.type?(:sym, :str)
          return node.value.to_s if node.type?(:sym, :str)

          :unknown
        end
      end
    end
  end
end
