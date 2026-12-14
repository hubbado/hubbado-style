# Change Log
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com/)
and this project adheres to [Semantic Versioning](http://semver.org/).

# [1.17.0 - 2026-12-14]
## Added
- Hubbado/DoubleQuotedTestDescription flags a test description in single
  quotes, and corrects it to double quotes with the same text. It covers `it`,
  `context`, `specify`, `example`, `scenario`, `feature`, TestBench `test` and
  the shared example names. `describe` is flagged only when its text has a
  space, so a describe that names code, such as `'#call'`, stays as it is

## Migration
- Run `rubocop -a` to put the test descriptions in double quotes

# [1.16.0 - 2026-12-11]
## Added
- Hubbado/DelegationWithOptions flags a `delegate` with `prefix:` or
  `allow_nil:`, and corrects it to a one-line method, such as
  `def master_rate_client_amount(...) = master_rate&.client_amount(...)`. A
  writer, and `allow_nil:` for a method that `nil` has, are reported but not
  corrected, because a one-line method would not behave as `delegate` does

## Migration
- Run `rubocop -a`, then check any writer or `allow_nil:` delegation that it
  reports and does not correct

# [1.15.0 - 2026-12-11]
## Added
- Hubbado/OneMethodPerDeclaration flags a `delegate`, `attr_reader`,
  `attr_writer` or `attr_accessor` that declares more than one name, and
  corrects it to one declaration for each name, with the options repeated on
  each line. It flags only a declaration that stands as a statement: one on a
  receiver, with a splat, given to another call (`private attr_reader`), with a
  modifier condition or whose value is used is left alone. A declaration with a
  comment inside it is reported but not corrected, so the comment is kept

## Migration
- Run `rubocop -a` to split the declarations that name more than one method

# [1.14.0 - 2026-12-04]
## Changed
- Hubbado/BlockEndNewline replaces Layout/BlockEndNewline. It allows a one-liner
  spec on the subject, `it { is_expected.to ... }`, to close on the last line of
  its expectation. Every other multiline block is flagged as before

# [1.13.0 - 2026-11-24]
## Changed
- Lint/FloatComparison skips `test/**/*`, where a test compares a value with
  the literal it expects and a float that differs shows as a failing test. It
  stays on in library code, where a wrong comparison is silent

# [1.12.0 - 2026-11-24]
## Changed
- Layout/LineLength allows a line that holds only a test or context name and
  `do`, so the name TestBench prints on a failure can be found in the source
- Naming/FileName skips `libexec/**/*`, where a launcher is named after the
  command in `bin/` that runs it
  (RuboCop's own `Rakefile.rb` exclusion is kept)
- Style/FormatStringToken is enabled explicitly, so a RuboCop release that
  disables it by default leaves it on

## Migration
- Join test and context names that were split over lines back onto one line
- A `libexec/` launcher needs no shebang to satisfy Naming/FileName

# [1.11.0 - 2026-11-21]
## Added
- Hubbado/MultilineInterpolation, which reports a string interpolation that
  runs over more than one line. It corrects nothing: name the value before the
  string

## Changed
- Style/MixinUsage skips `test/**/*_init.rb`, where a test's init file
  includes the namespace under test at the top level

## Migration
- Run `rubocop --only Hubbado/MultilineInterpolation`, and name each value it
  reports before its string by hand

# [1.10.0 - 2026-11-20]
## Changed
- Hubbado/MultilineMethodArgumentLineBreaks replaces
  Layout/MultilineMethodArgumentLineBreaks. It counts each keyword argument as
  one argument also where a block argument such as `&stream` follows the
  keywords, which RuboCop's cop does not

## Migration
- Rename a `.rubocop.yml` override or a disable of
  Layout/MultilineMethodArgumentLineBreaks to
  Hubbado/MultilineMethodArgumentLineBreaks
- Run `rubocop -a --only Hubbado/MultilineMethodArgumentLineBreaks`. Every
  offence can be corrected automatically

# [1.9.0 - 2026-11-20]
## Changed
- Layout/FirstArrayElementLineBreak, Layout/MultilineArrayLineBreaks,
  Layout/FirstHashElementLineBreak and Layout/MultilineHashKeyLineBreaks
  enabled, with AllowMultilineFinalElement: an array's or a hash's entries go
  all on one line, or one entry per line. An array or hash laid out one entry
  per line on purpose is not joined

## Migration
- Run `rubocop -a --only Layout/FirstArrayElementLineBreak,
  Layout/MultilineArrayLineBreaks,Layout/FirstHashElementLineBreak,
  Layout/MultilineHashKeyLineBreaks` (as one argument, without spaces).
  Every offence of the four cops can be corrected automatically

# [1.8.0 - 2026-11-20]
## Changed
- Layout/FirstMethodArgumentLineBreak and
  Layout/MultilineMethodArgumentLineBreaks enabled, with
  AllowMultilineFinalElement: a call's arguments go on one line, all on one
  line inside the brackets, or one per line. A call laid out one per line on
  purpose is not joined
- README: a call without brackets puts each argument on a line of its own
  when they do not all fit on one line; the example with the options together
  on the second line is now the bad one

## Migration
- Run `rubocop -a --only
  Layout/FirstMethodArgumentLineBreak,Layout/MultilineMethodArgumentLineBreaks`.
  Every offence of the two cops can be corrected automatically

# [1.7.0 - 2026-11-20]
## Changed
- Layout/BlockEndNewline enabled, in specs too: a block's `end` or `}` on the
  line of its body is an offence, so `rubocop -a` can no longer leave
  `do |x|` followed by a body and `end` on one line

## Migration
- Run `rubocop -a --only Layout/BlockEndNewline`. The spec style
  `let(:x) { Foo.call(` ... `) }` is an offence now; the correction puts the
  `}` on its own line

# [1.6.0 - 2026-11-01]
## Added
- Hubbado/UnusedMethodArgument, which replaces Lint/UnusedMethodArgument and
  ignores the arguments of a `record def`
- Layout/FirstMethodParameterLineBreak and
  Layout/MultilineMethodParameterLineBreaks enabled
- Settings from hubbado_core: SuggestExtensions, Metrics/ModuleLength,
  Naming/AccessorMethodName, Naming/VariableNumber, Style/Alias,
  Style/EmptyClassDefinition, Style/FloatDivision, Style/HashAsLastArrayItem
  and Lint/AmbiguousOperatorPrecedence disabled; Naming/BlockForwarding
  explicit; Style/ArgumentsForwarding not anonymous;
  Lint/UnusedMethodArgument not autocorrected; Style/FormatStringToken and
  Lint/ConstantDefinitionInBlock skip specs

## Changed
- Layout/ParameterAlignment uses with_fixed_indentation
- Style/HashSyntax EnforcedShorthandSyntax is either_consistent
- Target ruby version 4.0

## Migration
- Rename a `.rubocop.yml` override of Lint/UnusedMethodArgument to
  Hubbado/UnusedMethodArgument
- Delete `# rubocop:disable Lint/UnusedMethodArgument` on a `record def`
  (`rubocop -a` does this), and rename it to Hubbado/UnusedMethodArgument on
  any other method

# [1.5.2 - 2025-06-16]
## Fixed
- Naming/PredicateName renamed to Naming/PredicatePrefix

# [1.5.1 - 2025-05-30]
- Bumped version to publish package in rubygems

# [1.5.0 - 2025-04-11]
## Changed
- Style/IfUnlessModifier disabled
- Target ruby version 3.4

# [1.4.0 - 2023-04-17]
## Added
- Disable Metrics/ParameterLists

# [1.3.0 - 2023-04-05]
## Changed
- Added EnforcedShorthandSyntax: never to Style/HashSyntax
- Target ruby version 3.2

# [1.2.0 - 2023-01-24]
## Changed
- Target ruby version 3.1

# [1.1.0 - 2020-03-16]
## Changed
- Do not report on Metrics/AbcSize, Metrics/BlockLength,
  Metrics/CyclomaticComplexity or Metrics/PerceivedComplexity

# [1.0.1 - 2021-04-10]
## Fixed
- Don't scan the gems directory

# [1.0.0 - 2021-04-10]
## Added
- Fix version of this gem, using our Rails monolith Rubocop configuration as a base
