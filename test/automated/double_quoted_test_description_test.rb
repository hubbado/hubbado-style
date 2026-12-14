require_relative "../test_init"

# A test description is written for a person to read, so it is in double quotes. A describe that
# names code, such as '#call', stays as it is.
context "Double Quoted Test Description" do
  def self.description_cop_names(source)
    offenses(source).map(&:cop_name).grep("Hubbado/DoubleQuotedTestDescription")
  end

  context "Single-quoted descriptions" do
    source = <<~RUBY
      RSpec.describe 'an execution reclaimed after an interruption' do
        context 'when the retry budget is spent', :js do
          it 'does not perform the job' do
          end
        end

        it_behaves_like 'a skill selector control'
      end

      context 'Multiline Interpolation' do
        test 'Flagged' do
        end
      end
    RUBY

    test "Flagged" do
      assert(description_cop_names(source).size == 6)
    end

    test "Corrected to double quotes" do
      assert(corrected(source) == <<~RUBY)
        RSpec.describe "an execution reclaimed after an interruption" do
          context "when the retry budget is spent", :js do
            it "does not perform the job" do
            end
          end

          it_behaves_like "a skill selector control"
        end

        context "Multiline Interpolation" do
          test "Flagged" do
          end
        end
      RUBY
    end
  end

  context "Quotes and interpolation markers inside a description" do
    source = <<~'RUBY'
      it 'passes the factory\'s retention through' do
      end

      it 'says "refused" and shows #{tool} as written' do
      end
    RUBY

    test "Corrected to the same text" do
      assert(corrected(source) == <<~'RUBY')
        it "passes the factory's retention through" do
        end

        it "says \"refused\" and shows \#{tool} as written" do
        end
      RUBY
    end
  end

  context "A describe that names code" do
    cop_names = description_cop_names(<<~RUBY)
      RSpec.describe 'Users::Invite' do
        describe '.port' do
        end

        describe '#call' do
        end
      end
    RUBY

    test "Not flagged" do
      assert(cop_names.empty?)
    end
  end

  context "Strings that are not descriptions" do
    cop_names = description_cop_names(<<~RUBY)
      it "is valid" do
        expect(role).to eq 'assistant'
      end

      let(:name) { 'a name with spaces' }
      worker.it 'is a method on something else'
    RUBY

    test "Not flagged" do
      assert(cop_names.empty?)
    end
  end
end
