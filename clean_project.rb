require 'xcodeproj'
project_path = 'Kharcha Pani.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

# Find missing references and remove them
project.files.each do |file|
  next if file.real_path.exist?
  puts "Removing missing file reference: #{file.path}"
  file.remove_from_project
end

project.save
puts "Xcode project cleaned successfully!"
