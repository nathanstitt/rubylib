require 'nas/local_config'

module NAS

module Util

class Scale

    attr_reader :weight, :trust

    def initialize
	read
    end

    def read
	str=`#{LocalConfig::NAS_LIB_ROOT}util/scale-prog #{LocalConfig::SCALE_PORT}`
	@trust = ( str=~/GR/ )
	@weight=str.to_f
    end

end

end # module Util

end # module NAS
