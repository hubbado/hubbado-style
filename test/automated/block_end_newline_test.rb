require_relative "../test_init"

context "Block End Newline" do
  context "One-Liner Spec On Subject" do
    cop_names = block_end_newline_cop_names(<<~RUBY)
      it { is_expected.to have_content(
        t('.title', name: data.name)
      ) }
    RUBY

    test "Not flagged" do
      assert(cop_names.empty?)
    end
  end

  context "Negated One-Liner Spec On Subject" do
    cop_names = block_end_newline_cop_names(<<~RUBY)
      it { is_expected.not_to have_content(
        t('.title', name: data.name)
      ) }
    RUBY

    test "Not flagged" do
      assert(cop_names.empty?)
    end
  end

  context "Spec On Subject In A Do-End Block" do
    cop_names = block_end_newline_cop_names(<<~RUBY)
      it do is_expected.to have_content(
        t('.title', name: data.name)
      ) end
    RUBY

    test "Flagged once" do
      assert(cop_names == ["Hubbado/BlockEndNewline"])
    end
  end

  context "One-Liner Spec On Another Value" do
    cop_names = block_end_newline_cop_names(<<~RUBY)
      it { expect(rendered).to have_content(
        t('.title', name: data.name)
      ) }
    RUBY

    test "Flagged once" do
      assert(cop_names == ["Hubbado/BlockEndNewline"])
    end
  end

  context "Other Block" do
    cop_names = block_end_newline_cop_names(<<~RUBY)
      items.each { |item|
        process(item) }
    RUBY

    test "Flagged once" do
      assert(cop_names == ["Hubbado/BlockEndNewline"])
    end
  end
end
