require 'xcodeproj'
project_path = 'Kharcha Pani.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

# Clear all explicit files from the Compile Sources phase
# (Since Xcode 16 synchronized folders handle this automatically)
target.source_build_phase.files.each do |build_file|
    build_file.remove_from_project
end

project.save
puts "Cleared explicit compile sources to fix duplicate warnings!"
