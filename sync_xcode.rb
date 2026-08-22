require 'xcodeproj'
project_path = 'Kharcha Pani.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

# Add groups and files to Xcode project
def sync_group(project, parent_group, target, folder_path)
  Dir.entries(folder_path).each do |entry|
    next if entry == '.' or entry == '..' or entry == '.DS_Store'
    full_path = File.join(folder_path, entry)
    
    if File.directory?(full_path)
      # Create or find group
      group = parent_group.find_subpath(entry, true)
      sync_group(project, group, target, full_path)
    elsif full_path.end_with?('.swift')
      # Add file reference
      file_ref = parent_group.find_file_by_path(entry)
      unless file_ref
        file_ref = parent_group.new_file(full_path)
        target.add_file_references([file_ref])
      end
    end
  end
end

main_group = project.main_group.find_subpath('Kharcha Pani', true)
sync_group(project, main_group, target, 'Kharcha Pani')

project.save
puts "Xcode project updated successfully!"
