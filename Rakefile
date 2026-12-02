# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"
require "timeout"
require "yard"

def shell(*args)
  puts "running: #{args.join(' ')}"
  system(args.join(" "))
end

task :clean do
  shell("rm -rf pkg/ tmp/ coverage/ doc/ ")
end

task gem: [:build] do
  shell("gem install pkg/*")
end

task permissions: [:clean] do
  # One traversal replaces a six-level glob chain that printed "No such file
  # or directory" for every level this project does not have, skipped dotfiles
  # entirely, and silently stopped at depth six. .git is pruned: its objects
  # have no business being group-readable.
  shell("find . -path ./.git -prune -o -type d -exec chmod o+rx,g+rx {} + -o -type f -exec chmod o+r,g+r {} +")
end

task build: :permissions

YARD::Rake::YardocTask.new(:doc) do |t|
  t.files = %w[lib/**/*.rb - README.md CHANGELOG.md CONTRIBUTING.md LICENSE.txt]
  t.options = %w[--title laser-cutter --readme README.md --markup markdown --output-dir doc]
  # The README shows the images and the coverage badge under docs/, so the
  # site needs them at the same relative path.
  t.after = lambda do
    require "fileutils"
    FileUtils.mkdir_p("doc/docs")
    # Ensure images exist relative to the index.html
    FileUtils.cp_r(%w[docs/images docs/badges], "doc/docs")
    system("open", "doc/index.html") if RUBY_PLATFORM.include?("darwin") && !ENV["CI"]
  end
end

RSpec::Core::RakeTask.new(:spec)

task default: :spec
