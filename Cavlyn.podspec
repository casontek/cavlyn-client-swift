Pod::Spec.new do |s|
  s.name             = 'Cavlyn'
  s.version          = '0.1.0'
  s.summary          = 'Native iOS SDK for Cavlyn dynamic links, universal links, and mobile measurement.'
  s.description      = <<-DESC
Native Swift SDK providing Universal Link parsing, deferred install attribution,
Apple Search Ads AdServices integration, and real-time conversion dispatching.
                       DESC
  s.homepage         = 'https://github.com/casontek/cavlyn-client-swift'
  s.license          = { :type => 'Apache-2.0', :file => 'LICENSE' }
  s.author           = { 'Cavlyn' => 'dev@cavlyn.com' }
  s.source           = { :git => 'https://github.com/casontek/cavlyn-client-swift.git', :tag => s.version.to_s }
  s.ios.deployment_target = '13.0'
  s.swift_version    = '5.9'
  s.source_files     = 'Sources/Cavlyn/**/*.swift'
  s.frameworks       = 'Foundation'
  s.weak_frameworks  = 'AdServices'
end
