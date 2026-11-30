#!/usr/bin/env ruby
# Synchronize the Kotlin version source with Godot, Android export and README.
require "fileutils"

ROOT = File.expand_path("../..", __dir__)
VERSION_SOURCE = File.join(ROOT, "builtsrc", "version.kt")
PROJECT_FILE = File.join(ROOT, "project.godot")
PRESET_FILE = File.join(ROOT, "export_presets.cfg")
README_FILE = File.join(ROOT, "README.md")

def read_constant(source, name, kind)
  pattern =
    if kind == :string
      /const\\s+val\\s+#{Regexp.escape(name)}\\s*=\\s*"([^"]+)"/
    else
      /const\\s+val\\s+#{Regexp.escape(name)}\\s*=\\s*(\\d+)/
    end
  match = source.match(pattern)
  abort("Missing #{name} in #{VERSION_SOURCE}") unless match
  kind == :string ? match[1] : Integer(match[1], 10)
end

def version_data
  source = File.read(VERSION_SOURCE, encoding: "UTF-8")
  major = read_constant(source, "MAJOR", :integer)
  minor = read_constant(source, "MINOR", :integer)
  patch = read_constant(source, "PATCH", :integer)
  channel = read_constant(source, "CHANNEL", :string)
  build = read_constant(source, "BUILD", :integer)

  variants = { "dev" => 1, "beta" => 2, "rc" => 3, "stable" => 4 }
  abort("Unsupported version channel: #{channel}") unless variants.key?(channel)
  abort("Version components must be non-negative") if [major, minor, patch, build].any?(&:negative?)
  abort("Stable versions must use BUILD = 0") if channel == "stable" && build != 0
  abort("Development channels require BUILD greater than zero") if channel != "stable" && build.zero?

  base = "#{major}.#{minor}.#{patch}"
  name = channel == "stable" ? base : "#{base}-#{channel}.#{build}"
  code = major * 100_000_000 + minor * 1_000_000 + patch * 10_000 + build * 10 + variants.fetch(channel)
  {
    major: major,
    minor: minor,
    patch: patch,
    channel: channel,
    build: build,
    name: name,
    code: code,
    prerelease: channel != "stable"
  }
end

def replace_exactly_once(path, pattern, replacement)
  text = File.read(path, encoding: "UTF-8")
  matches = text.scan(pattern).length
  abort("Expected one version marker in #{path}, found #{matches}") unless matches == 1
  updated = text.sub(pattern, replacement)
  File.write(path, updated, mode: "w", encoding: "UTF-8")
end

def synchronize(data)
  replace_exactly_once(
    PROJECT_FILE,
    /^; Project version: .+$/,
    "; Project version: #{data[:name]}"
  )
  replace_exactly_once(
    PROJECT_FILE,
    /^config\\/version="[^"]+"$/,
    "config/version=\"#{data[:name]}\""
  )
  replace_exactly_once(
    PRESET_FILE,
    /^version\\/code=\\d+$/,
    "version/code=#{data[:code]}"
  )
  replace_exactly_once(
    PRESET_FILE,
    /^version\\/name="[^"]+"$/,
    "version/name=\"#{data[:name]}\""
  )
  replace_exactly_once(
    README_FILE,
    /^- \\*\\*Current development version:\\*\\* `[^`]+`.*$/,
    "- **Current development version:** `#{data[:name]}` (Godot source; signed Android APK builds run through GitHub Actions)."
  )
end

def validate(data)
  expected = {
    PROJECT_FILE => [
      [/^; Project version: .+$/, "; Project version: #{data[:name]}"],
      [/^config\\/version="[^"]+"$/, "config/version=\"#{data[:name]}\""]
    ],
    PRESET_FILE => [
      [/^version\\/code=\\d+$/, "version/code=#{data[:code]}"],
      [/^version\\/name="[^"]+"$/, "version/name=\"#{data[:name]}\""]
    ],
    README_FILE => [
      [/^- \\*\\*Current development version:\\*\\* `[^`]+`.*$/, "- **Current development version:** `#{data[:name]}`"]
    ]
  }

  expected.each do |path, checks|
    text = File.read(path, encoding: "UTF-8")
    checks.each do |pattern, expected_line|
      abort("Version mismatch in #{path}; expected #{expected_line}") unless text.match?(pattern) && text.lines.any? { |line| line.chomp == expected_line }
    end
  end

  notes_path = File.join(ROOT, "release notes", "#{data[:name]}.md")
  abort("Release notes must be written before building: #{notes_path}") unless File.file?(notes_path) && File.size(notes_path).positive?
  notes = File.read(notes_path, encoding: "UTF-8")
  abort("Release notes heading does not match #{data[:name]}") unless notes.include?("# Little World — #{data[:name]}")
end

data = version_data
mode = ARGV.find { |arg| %w[--sync --check --print].include?(arg) } || "--print"

case mode
when "--sync"
  synchronize(data)
  validate(data)
when "--check"
  validate(data)
when "--print"
  puts data[:name]
else
  abort("Unsupported mode: #{mode}")
end

github_output_index = ARGV.index("--github-output")
if github_output_index
  output_path = ARGV[github_output_index + 1]
  abort("--github-output requires a file path") if output_path.to_s.empty?
  File.open(output_path, "a", encoding: "UTF-8") do |file|
    file.puts("version=#{data[:name]}")
    file.puts("version_code=#{data[:code]}")
    file.puts("prerelease=#{data[:prerelease]}")
    file.puts("release_notes_path=release notes/#{data[:name]}.md")
  end
end

puts("Version #{data[:name]} (#{data[:code]})") unless mode == "--print"
