require 'nas/dbtables/dbtables'
require 'nas/inv/sku'
module NAS

module INV

class Barcode < DBTables::Barcode

    def Barcode.create( sku, barcode )
	bcs = Barcode.matching( Hash['value'=>barcode] )
	if bcs.empty?
	    Barcode.new( Hash['value'=>barcode,'sku_id'=>sku.db_pk,'times_tried'=>1] )
	else
	    bcs.first
	end
    end

    def initialize( var )
	super( var )
    end
    private :initialize

    def sku( inc_try = false )
	if self.times_tried >= LocalConfig::VENDOR_BARCODE_TRUST_TIMES
	    SKU.new( sku_id )
	else
	    self.times_tried+=1 if inc_try
	    nil
	end
    end

    def Barcode.remove( sku )
	DB.instance.exec( 'delete from barcode where sku_id = ' + sku.db_pk )
    end

    def Barcode.find_sku( barcode, inc_try=true )
	h = Hash[ 'value' => barcode ] 
	bc=nil
	Barcode.matching( h ).each{ | b | bc=b }
	if bc
	    bc.sku( inc_try )
	else
	   nil 
	end
     end


    def destroy
	DB.instance.exec( 'delete from barcode where value = ' + DB.quote( value ) )
    end

end # class Barcode

end #module INV

end #module NAS
