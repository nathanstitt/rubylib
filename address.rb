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
	attr_reader :city, :state, :zip

	def success?
	    ( city && state && zip ) && ( ! city.empty? && ! state.empty? && ! zip.empty? )
	end

	def transfer(h)
	    h['city']=city
	    h['state']=state
	    h['zip']=zip
	end

	def zip=( z )
	    @zip=z.strip
	end
	def city=(ct)
	    @city = ct.gsub(/\W/,'')
	end
	def state=(st)
	    @state=st.gsub!(/\W/,'')
	end
    end

    def Address.ParseLastLine( line )
	results = ParseResult.new
	zip_start = line=~/[\-0-9]{5,}/
	if zip_start
	    results.zip=line[/[\-0-9]{5,}/]
	    st = line[0...zip_start]
	    st_start = st=~/\w+\W+$/
	    if st_start
		results.state=st[st_start...st.size].strip
		results.city = st[0...st_start].strip
	    end
	end
	#puts city + ' : ' + state + ' : ' +  zip
	results
    end
end


end # module NAS
