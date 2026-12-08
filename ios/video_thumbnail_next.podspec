#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html
#
Pod::Spec.new do |s|
  s.name             = 'video_thumbnail_next'
  s.version          = '0.6.0'
  s.summary          = 'Create thumbnails from local video files or video URLs.'
  s.description      = <<-DESC
A Flutter plugin that generates image thumbnails from video files or URLs. Maintained fork of video_thumbnail.
                       DESC
  s.homepage         = 'https://github.com/cntoss/video_thumbnail_next'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'video_thumbnail_next contributors' => 'ad01santosh@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.public_header_files = 'Classes/**/*.h'
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'USER_HEADER_SEARCH_PATHS' => '$(inherited) ${PODS_ROOT}/libwebp/**'
  }
  s.dependency 'Flutter'
  s.dependency 'libwebp'

  s.ios.deployment_target = '12.0'
end
