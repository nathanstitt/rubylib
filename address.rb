require 'nas/db/row'
require 'nas/util'

module NAS

class Address



    DB_TABLE = 'address'
    DB_SEQ = 'address_seq'
    DB_FIELDS = Array[ 'id','name', 'line1', 'line2', 'city', 'state', 'zip' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    class ParseResult
	attr_accessor :city, :state, :zip

	def to_s
	    "#{city}, #{state} #{zip}"
	end

	def initialize
	    @city = @state = @zip = ''
	end

	def success?
	    ( ! city.empty? && ! state.empty? && ! zip.empty? )
	end

	def transfer(h)
	    h['city']=city
	    h['state']=state
	    h['zip']=zip
	end

    end

    def Address.ParseLastLine( line )
	results = ParseResult.new
	match = /.*(\d{5}-*\d*)\s*$/.match(line)
	if match
	    results.zip=match[1]
	    match = /.*(\w{2})\W+/.match( line[ 0, match.begin(1) ] )
	    if match
		results.state=match[1]
		match =/\s*([\.|\w|\s]+)\W+/.match( line[ 0, match.begin(1) ] )
		if match
		    results.city = match[1]
		end
	    end
	end
	results
    end
end


end # module NAS
