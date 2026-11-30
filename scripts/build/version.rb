#!/usr/bin/env ruby
# Synchronize the Kotlin version source with Godot, Android export and README.
ROOT = File.expand_path("../..", __dir__)
VERSION_SOURCE = File.join(ROOT, "builtsrc", "version.kt")
PROJECT_FILE = File.join(ROOT, "project.godot")
PRESET_FILE = File.join(ROOT, "export_presets.cfg")
README_FILE = File.join(ROOT, "README.md")

def read_constant(source, name, kind)
  pattern = if kind == :string
    Regexp.new("const\\s+val\\s+#{Regexp.escape(name)}\\s*=\\s*\"([^\"]+)\"")
  else
    Regexp.new("const\\s+val\\s+#{Regexp.escape(name)}\\s*=\\s*(\\d+)")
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
  abort("Development BUILD must not exceed 999") if channel != "stable" && build > 999

  base = "#{major}.#{minor}.#{patch}"
  name = channel == "stable" ? base : "#{base}-#{channel}.#{build}"
  base_code = major * 100_000_000 + minor * 1_000_000 + patch * 10_000
  # Reserve the final 10,000-code slot for the stable build so promoting the
  # same patch from a pre-release never lowers Android's versionCode.
  code = channel == "stable" ? base_code + 9_999 : base_code + build * 10 + variants.fetch(channel)
  { name: name, code: code, prerelease: channel != "stable" }
end

def replace_line(path, prefix, replacement)
  lines = File.readlines(path, encoding: "UTF-8")
  indexes = lines.each_index.select { |index| lines[index].start_with?(prefix) }
  abort("Expected one '#{prefix}' marker in #{path}, found #{indexes.length}") unless indexes.length == 1
  lines[indexes.first] = replacement + "\n"
  File.write(path, lines.join, encoding: "UTF-8")
end

def expected_line?(path, prefix, expected)
  lines = File.readlines(path, encoding: "UTF-8").map(&:chomp)
  lines.count { |line| line.start_with?(prefix) && line == expected } == 1
end

def synchronize(data)
  replace_line(PROJECT_FILE, "; Project version:", "; Project version: #{data[:name]}")
  replace_line(PROJECT_FILE, "config/version=", "config/version=\"#{data[:name]}\"")
  replace_line(PRESET_FILE, "version/code=", "version/code=#{data[:code]}")
  replace_line(PRESET_FILE, "version/name=", "version/name=\"#{data[:name]}\"")
  replace_line(
    README_FILE,
    "- **Current development version:**",
    "- **Current development version:** `#{data[:name]}` (Godot source; signed Android APK builds run through GitHub Actions)."
  )
end

def validate(data)
  checks = [
    [PROJECT_FILE, "; Project version:", "; Project version: #{data[:name]}"],
    [PROJECT_FILE, "config/version=", "config/version=\"#{data[:name]}\""],
    [PRESET_FILE, "version/code=", "version/code=#{data[:code]}"],
    [PRESET_FILE, "version/name=", "version/name=\"#{data[:name]}\""]
  ]
  checks.each do |path, prefix, expected|
    abort("Version mismatch in #{path}; expected #{expected}") unless expected_line?(path, prefix, expected)
  end

  readme = File.read(README_FILE, encoding: "UTF-8")
  current_line = readme.lines.find { |line| line.start_with?("- **Current development version:**") }
  abort("README current version is not synchronized") unless current_line&.include?("`#{data[:name]}`")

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
