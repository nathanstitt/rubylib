require 'nas/db'

module NAS

module SalesTax



    def SalesTax.get_rate( zip )
	res=DB.instance.exec("select rate from tax_rates where zip = #{zip.to_i}")
	if res.num_tuples > 0
	    res.getvalue( 0, 0 ).to_f
	else
	    nil
	end
    end



end



end

