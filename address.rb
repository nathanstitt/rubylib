require 'nas/db/row'
require 'nas/util'

require 'nas/db'
require 'nas/db/row'

module NAS

class Address <  DBTables::Address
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
	    match = /.*\s(\w+)\W+/.match( line[ 0, match.begin(1) ] )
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
