require 'nas/db'
require 'nas/db/row'

module NAS

module INV

class SOAddress <  DBTables::SoAddress
    def initialize( var )
	super( var )
    end
end

end # module inv

end # module NAS
