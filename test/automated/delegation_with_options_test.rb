require_relative "../test_init"

# A delegation with prefix: or allow_nil: is a one-line method, which a search for its name finds.
context "Delegation With Options" do
  def self.delegation_cop_names(source)
    offenses(source).map(&:cop_name).grep("Hubbado/DelegationWithOptions")
  end

  context "prefix: true" do
    source = <<~RUBY
      class Example
        delegate :client_amount, to: :master_rate, prefix: true
      end
    RUBY

    test "Flagged" do
      assert(delegation_cop_names(source) == ["Hubbado/DelegationWithOptions"])
    end

    test "Corrected to a one-line method named with the target" do
      assert(corrected(source) == <<~RUBY)
        class Example
          def master_rate_client_amount(...) = master_rate.client_amount(...)
        end
      RUBY
    end
  end

  context "A named prefix" do
    source = <<~RUBY
      class Example
        delegate :name, to: :resource, prefix: :worker
      end
    RUBY

    test "Corrected to a one-line method named with the prefix" do
      assert(corrected(source) == <<~RUBY)
        class Example
          def worker_name(...) = resource.name(...)
        end
      RUBY
    end
  end

  context "allow_nil: true" do
    source = <<~RUBY
      class Example
        delegate :client_amount, to: :master_rate, prefix: true, allow_nil: true
      end
    RUBY

    test "Corrected to a one-line method that calls the target safely" do
      assert(corrected(source) == <<~RUBY)
        class Example
          def master_rate_client_amount(...) = master_rate&.client_amount(...)
        end
      RUBY
    end
  end

  context "private: true" do
    source = <<~RUBY
      class Example
        delegate :name, to: :resource, allow_nil: true, private: true
      end
    RUBY

    test "Corrected to a private one-line method" do
      assert(corrected(source) == <<~RUBY)
        class Example
          private def name(...) = resource&.name(...)
        end
      RUBY
    end
  end

  context "Delegation to the class" do
    source = <<~RUBY
      class Example
        delegate :table_name, to: :class, prefix: :model
      end
    RUBY

    test "Corrected to call self.class" do
      assert(corrected(source) == <<~RUBY)
        class Example
          def model_table_name(...) = self.class.table_name(...)
        end
      RUBY
    end
  end

  context "Two names" do
    source = <<~RUBY
      class Example
        delegate :name, :email, to: :resource, prefix: true
      end
    RUBY

    test "Corrected to a one-line method for each name" do
      assert(corrected(source) == <<~RUBY)
        class Example
          def resource_name(...) = resource.name(...)
          def resource_email(...) = resource.email(...)
        end
      RUBY
    end
  end

  context "A writer" do
    source = <<~RUBY
      class Example
        delegate :name=, to: :resource, prefix: true
      end
    RUBY

    test "Flagged" do
      assert(delegation_cop_names(source) == ["Hubbado/DelegationWithOptions"])
    end

    test "Not corrected, because a writer cannot be a one-line method" do
      assert(corrected(source) == source)
    end
  end

  context "allow_nil: true for a method that nil has" do
    source = <<~RUBY
      class Example
        delegate :to_s, to: :resource, allow_nil: true
      end
    RUBY

    test "Flagged" do
      assert(delegation_cop_names(source) == ["Hubbado/DelegationWithOptions"])
    end

    test "Not corrected, because delegate calls it on nil and the safe call does not" do
      assert(corrected(source) == source)
    end
  end

  context "allow_nil: true for a method that ActiveSupport gives nil" do
    source = <<~RUBY
      class Example
        delegate :blank?, to: :resource, allow_nil: true
      end
    RUBY

    test "Not corrected, because delegate calls it on nil in the application" do
      assert(corrected(source) == source)
    end
  end

  context "An option whose key is not a symbol" do
    source = <<~RUBY
      class Example
        delegate :name, "to" => :resource, prefix: true
      end
    RUBY

    test "Flagged, without an error" do
      assert(delegation_cop_names(source) == ["Hubbado/DelegationWithOptions"])
    end

    test "Not corrected, because its target is not known" do
      assert(corrected(source) == source)
    end
  end

  context "A delegation with neither option" do
    source = <<~RUBY
      class Example
        delegate :name, to: :resource
        delegate :email, to: :resource, private: true
      end
    RUBY

    test "Not flagged" do
      assert(delegation_cop_names(source).empty?)
    end
  end
end
