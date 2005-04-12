require 'nas/dbtables/dbtables'

module NAS

class Address <  DBTables::Address

    class BlankAddress
	attr_reader :name, :company, :line1, :line2, :city, :state, :zip, :country, :unparsable
	def initialize
	    @name=@company=@line1=@line2=@city=@state=@zip=@country=@unparsable=String.new
	end
    end
    BLANK=BlankAddress.new

    def initialize( var )
	super( var )
    end

    def country
	@country ? @country : ''
    end

    def cityStateZip
	return unparsable if unparsable && ! unparsable.empty?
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

    def Address.Find_or_Create( name,company,line1,line2,city,state,zip,country,unparsable )
	h=Hash[
	    'name'=>name,
	    'company'=>company,
	    'line1'=>line1,
	    'line2'=>line2,
	    'city'=>city,
	    'state'=>state,
	    'zip'=>zip,
	    'country'=>country,
	    'unparsable'=>unparsable
	]
	addr=Address.find_one_matching( h )
	addr=Address.new( h ) if addr.nil?
	return addr 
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
