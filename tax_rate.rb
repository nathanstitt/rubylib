require 'nas/db'

module NAS


    class TaxRate

	attr_reader :city, :state, :county, :rate

	def initialize( val )
	    @city=val[0]
	    @state=val[1]
	    @county=val[2]
	    @rate=val[3].to_f
	end


	def TaxRate.find( zip, city=nil, state=nil, county=nil )
	    zip = zip.gsub(/\-\d+/,'')
	    sql ='from tax_rates where zip=' + DB.quote(zip)
	    sql += ' and city=' + DB.quote(city.upcase) if city
	    sql += ' and state=' + DB.quote(state.upcase) if state
	    sql += ' and county=' + DB.quote(county.upcase) if county
	    if DB.instance.singleval( 'select count(*) ' + sql ) == 1
		rates = DB.instance.single_row( 'select city,state,county,combined_tax ' + sql )
		return TaxRate.new( rates ) if ! rates.empty?
	    else
		rates=DB.instance.single_row( 'select city,state,county,combined_tax ' + sql + ' and gendef=\'Y\'' )
		return TaxRate.new( rates ) if ! rates.empty?
	    end
	    nil
	end
    end


    







end # module NAS
