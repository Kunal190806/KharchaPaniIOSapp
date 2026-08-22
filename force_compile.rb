require 'xcodeproj'
project_path = 'Kharcha Pani.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

# Create a new normal group to bypass the synchronized folder issue
source_group = project.main_group.find_subpath('Kharcha_Sources', true)

# Find all Swift files recursively
swift_files = Dir.glob('Kharcha Pani/**/*.swift')

swift_files.each do |file_path|
  # Avoid adding the same file twice
  file_ref = source_group.files.find { |f| f.real_path.to_s == File.expand_path(file_path) }
  unless file_ref
    file_ref = source_group.new_reference(file_path)
  end
  
  # Add to Compile Sources
  unless target.source_build_phase.files.any? { |f| f.file_ref == file_ref }
    target.source_build_phase.add_file_reference(file_ref)
    puts "Added to Compile Sources: #{file_path}"
  end
end

project.save
puts "Successfully added all Swift files to the build phase!"
