#!/usr/bin/env ruby
# Idempotent script to add the BetweenUsWidgetExtension target to ios/Runner.xcodeproj.
# Run ONLY on macOS / Codemagic (uses the `xcodeproj` gem shipped with CocoaPods).
# Do NOT hand-edit ios/Runner.xcodeproj/project.pbxproj on Windows.

require 'xcodeproj'

project_path = File.expand_path('../ios/Runner.xcodeproj', __dir__)
project = Xcodeproj::Project.open(project_path)

target_name = 'BetweenUsWidgetExtension'
if project.targets.any? { |t| t.name == target_name }
  puts "✓ Target #{target_name} already exists — skipping."
  exit 0
end

runner_target = project.targets.find { |t| t.name == 'Runner' }
raise 'Could not find Runner target in Runner.xcodeproj' unless runner_target

widget_target = project.new_target(:app_extension, target_name, :ios, '15.0', nil, :swift)

widget_group = project.main_group.find_subpath('BetweenUsWidget', true)
widget_group.set_source_tree('<group>')
widget_group.set_path('BetweenUsWidget')

swift_files = %w[BetweenUsWidget.swift BetweenUsWidgetBundle.swift]
swift_files.each do |filename|
  file_ref = widget_group.files.find { |f| f.path == filename } || widget_group.new_file(filename)
  widget_target.source_build_phase.add_file_reference(file_ref, true)
end

assets_ref = widget_group.files.find { |f| f.path == 'Assets.xcassets' } || widget_group.new_file('Assets.xcassets')
widget_target.resources_build_phase.add_file_reference(assets_ref, true)

%w[Info.plist BetweenUsWidget.entitlements].each do |filename|
  widget_group.files.find { |f| f.path == filename } || widget_group.new_file(filename)
end

widget_target.build_configurations.each do |config|
  s = config.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.betweenus.betweenUs.BetweenUsWidget'
  s['INFOPLIST_FILE'] = 'BetweenUsWidget/Info.plist'
  s['CODE_SIGN_ENTITLEMENTS'] = 'BetweenUsWidget/BetweenUsWidget.entitlements'
  s['SWIFT_VERSION'] = '5.0'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
  s['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
  s['SKIP_INSTALL'] = 'YES'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['CLANG_ENABLE_MODULES'] = 'YES'
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
end

# Embed the extension inside Runner.app/PlugIns
embed_phase = runner_target.copy_files_build_phases.find { |p| p.name == 'Embed Foundation Extensions' }
unless embed_phase
  embed_phase = runner_target.new_copy_files_build_phase('Embed Foundation Extensions')
  embed_phase.symbol_dst_subfolder_spec = :plug_ins
end

build_file = embed_phase.add_file_reference(widget_target.product_reference, true)
build_file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

# Prevent Xcode "Cycle inside Runner" (Embed Foundation Extensions <-> Thin Binary):
# move the embed phase BEFORE the "Thin Binary" shell script phase.
thin_phase_index = runner_target.build_phases.find_index { |p| p.respond_to?(:name) && p.name == 'Thin Binary' }
if thin_phase_index
  runner_target.build_phases.delete(embed_phase)
  runner_target.build_phases.insert(thin_phase_index, embed_phase)
end

runner_target.add_dependency(widget_target)

project.save
puts "✓ Added #{target_name} and embedded it in Runner.xcodeproj"
