require_relative "../test_init"

# Each delegate, attr_reader, attr_writer and attr_accessor declares one method, on its own line.
context "One Method Per Declaration" do
  def self.declaration_cop_names(source)
    offenses(source).map(&:cop_name).grep("Hubbado/OneMethodPerDeclaration")
  end

  context "attr_reader with two names" do
    source = <<~RUBY
      class Example
        attr_reader :name, :email
      end
    RUBY

    test "Flagged" do
      assert(declaration_cop_names(source) == ["Hubbado/OneMethodPerDeclaration"])
    end

    test "Corrected to one declaration for each name" do
      assert(corrected(source) == <<~RUBY)
        class Example
          attr_reader :name
          attr_reader :email
        end
      RUBY
    end
  end

  context "attr_writer and attr_accessor with two names" do
    source = <<~RUBY
      class Example
        attr_writer :name, :email
        attr_accessor :result, :error
      end
    RUBY

    test "Each flagged" do
      assert(declaration_cop_names(source) == [
        "Hubbado/OneMethodPerDeclaration",
        "Hubbado/OneMethodPerDeclaration"
      ])
    end
  end

  context "delegate with two names and its options" do
    source = <<~RUBY
      class Example
        delegate :worker_state, :terms, to: :worker, private: true
      end
    RUBY

    test "Flagged" do
      assert(declaration_cop_names(source) == ["Hubbado/OneMethodPerDeclaration"])
    end

    test "Corrected to one declaration for each name, each with the options" do
      assert(corrected(source) == <<~RUBY)
        class Example
          delegate :worker_state, to: :worker, private: true
          delegate :terms, to: :worker, private: true
        end
      RUBY
    end
  end

  context "delegate with its names over several lines" do
    source = <<~RUBY
      class Example
        delegate :id,
          :worker_state,
          :terms,
          to: :worker
      end
    RUBY

    test "Corrected to one declaration for each name" do
      assert(corrected(source) == <<~RUBY)
        class Example
          delegate :id, to: :worker
          delegate :worker_state, to: :worker
          delegate :terms, to: :worker
        end
      RUBY
    end
  end

  context "delegate with its options over several lines" do
    source = <<~RUBY
      class Example
        delegate :id,
          :terms,
          to: :worker,
          private: true
      end
    RUBY

    test "Corrected to one declaration for each name, with the options on its line" do
      assert(corrected(source) == <<~RUBY)
        class Example
          delegate :id, to: :worker, private: true
          delegate :terms, to: :worker, private: true
        end
      RUBY
    end
  end

  context "One name" do
    source = <<~RUBY
      class Example
        attr_reader :name
        delegate :terms, to: :worker
      end
    RUBY

    test "Not flagged" do
      assert(declaration_cop_names(source).empty?)
    end
  end

  context "Names given by a splat" do
    source = <<~RUBY
      class Example
        attr_reader(*FIELDS)
      end
    RUBY

    test "Not flagged" do
      assert(declaration_cop_names(source).empty?)
    end
  end

  context "A declaration given to another call, such as private" do
    source = <<~RUBY
      class Example
        private attr_reader :name, :email
      end
    RUBY

    test "Not flagged, because splitting it would leave the later names public" do
      assert(declaration_cop_names(source).empty?)
    end
  end

  context "A declaration with a modifier condition" do
    source = <<~RUBY
      class Example
        attr_reader :name, :email if ENABLED
      end
    RUBY

    test "Not flagged, because splitting it would declare the first name with no condition" do
      assert(declaration_cop_names(source).empty?)
    end
  end

  context "A declaration whose value is assigned" do
    source = <<~RUBY
      class Example
        readers = attr_reader :name, :email
      end
    RUBY

    test "Not flagged, because two statements cannot stand in its place" do
      assert(declaration_cop_names(source).empty?)
    end
  end

  context "A declaration alone in a block" do
    source = <<~RUBY
      included do
        attr_reader :name, :email
      end
    RUBY

    test "Flagged" do
      assert(declaration_cop_names(source) == ["Hubbado/OneMethodPerDeclaration"])
    end
  end

  context "A declaration with a comment inside it" do
    source = <<~RUBY
      class Example
        delegate :id, # read by the serializer
          :terms,
          to: :worker
      end
    RUBY

    test "Flagged" do
      assert(declaration_cop_names(source) == ["Hubbado/OneMethodPerDeclaration"])
    end

    test "Not corrected, so that the comment is kept" do
      assert(corrected(source) == source)
    end
  end

  context "A call on a receiver" do
    source = <<~RUBY
      Example.attr_reader :name, :email
    RUBY

    test "Not flagged" do
      assert(declaration_cop_names(source).empty?)
    end
  end
end
