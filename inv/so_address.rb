require 'nas/db'
require 'nas/db/row'

module NAS

module INV

class SOAddress <  DBTables::SoAddress
    def initialize( var )
	super( var )
    end

    def cityStateZip
	ret=''
	if city && ! city.empty?
	    ret = city
	end
	if state && ! state.empty?
	    ret += ', ' if ! ret.empty?
	    ret += state
	end
	if zip && ! zip.empty?
	    ret += ' ' if ! ret.empty?
	    ret += zip
	end
	ret
    end
end

end # module inv

end # module NAS
