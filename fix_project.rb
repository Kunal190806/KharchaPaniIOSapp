require 'xcodeproj'
project_path = 'Kharcha Pani.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

# Helper to recursively add files to group and target
def add_files(project, target, current_group, current_dir)
  Dir.entries(current_dir).each do |entry|
    next if entry == '.' or entry == '..' or entry == '.DS_Store'
    
    path = File.join(current_dir, entry)
    
    if File.directory?(path)
      # Find or create group
      group = current_group.children.find { |c| c.is_a?(Xcodeproj::Project::Object::PBXGroup) && c.name == entry || c.path == entry }
      unless group
        group = current_group.new_group(entry, entry)
      end
      add_files(project, target, group, path)
    elsif path.end_with?('.swift')
      # Check if file is already in the group
      file_ref = current_group.files.find { |f| f.path == entry }
      unless file_ref
        file_ref = current_group.new_file(path)
      end
      
      # Ensure file is in the compile sources phase
      unless target.source_build_phase.files.any? { |f| f.file_ref == file_ref }
        target.source_build_phase.add_file_reference(file_ref)
        puts "Added to Compile Sources: #{path}"
      end
    end
  end
end

main_group = project.main_group.children.find { |c| c.name == 'Kharcha Pani' || c.path == 'Kharcha Pani' }
if main_group.nil?
  puts "Could not find main group!"
  exit(1)
end

# Check if it's a synced folder (Xcode 16+)
if main_group.class.name.include?("PBXFileSystemSynchronizedRootGroup")
  puts "This is a synchronized folder, we can't manually add files this way."
else
  add_files(project, target, main_group, 'Kharcha Pani')
  project.save
  puts "Project successfully updated with all Swift files!"
end
