require 'xcodeproj'
project_path = 'Kharcha Pani.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

source_group = project.main_group.find_subpath('Kharcha_Sources', true)
file_path = 'Kharcha Pani/GoogleService-Info.plist'

file_ref = source_group.files.find { |f| f.real_path.to_s == File.expand_path(file_path) }
unless file_ref
  file_ref = source_group.new_reference(file_path)
end

unless target.resources_build_phase.files.any? { |f| f.file_ref == file_ref }
  target.resources_build_phase.add_file_reference(file_ref)
  puts "Added to Resources: #{file_path}"
end

project.save
puts "Done!"
