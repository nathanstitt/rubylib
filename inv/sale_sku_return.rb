module NAS

module INV

class SaleSKUReturn    
    DB_TABLE = 'sale_sku_returns'
    DB_SEQ = 'sale_sku_returns_seq'
    DB_FIELDS = Array['id', 'sale_sku_id', 'reason', 'TIMEoccured']
    include DB::Row


    def initialize( var )
	initialize_vars( var )
    end


    def sale_sku
	SaleSKU.new( nil, sale_sku_id )
    end


    def SaleSKUReturn.find( sale_sku )
	res = DB.instance.exec( 'select ' + fields + ' from sale_sku_returns where sale_sku_id = ' + sale_sku.db_pk.to_s )
	if res.num_tuples > 0
	    tuple = res[0]
	    return SaleSKUReturn.new( Util.DB2Hash( res, tuple ) )
	else
	    return nil
	end
    end

    def SaleSKUReturn.find_on_date( date )
	returns = Array.new
	res = DB.instance.exec( 'select ' + fields + ' from ' + DB_TABLE + ' where ' + DB.date_trunc('day','occured') + ' = \'' + date.strftime('%Y-%m-%d') + '\'' )
	res.each do | tuple |
	    returns.push( INV::SaleSKUReturn.new( Util.DB2Hash( res, tuple ) ) )
	end
	returns
    end

    def SaleSKUReturn.find_between_dates( start,finish )
	returns = Array.new
	res = DB.instance.exec( "select #{fields} from #{DB_TABLE} where occured >= '#{start.strftime('%Y-%m-%d')}' and occured <= '#{finish.strftime('%Y-%m-%d')}'" )
	res.each do | tuple |
	    returns.push( INV::SaleSKUReturn.new( Util.DB2Hash( res, tuple ) ) )
	end
	returns
    end

end

end # module INV

end # module NAS
