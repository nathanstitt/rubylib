require 'nas/util/all_but_first'

module NAS

class DB

class Comma < ::NAS::Util::AllButFirst

    def initialize
	super(',')
    end
end

end # class DB

end # module NAS
