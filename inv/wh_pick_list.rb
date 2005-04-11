require 'nas/inv/wh_shipment_form'



module NAS

module INV

class WHPickList < WHShipmentForm


   SKUWIDTHS=[15,15,10,10,30,70,25,25 ]
   def add_sku_header
       super
       return if @suppress_headings
       self.SetLargeFont
       Cell( SKUWIDTHS[0], 5, "Loc", 'B', 0 )
       Cell( SKUWIDTHS[1], 5, "Req", 'B', 0 )
       Cell( SKUWIDTHS[2], 5, "Ship", 'B', 0 )
       Cell( SKUWIDTHS[3], 5, "Back", 'B', 0 )
       Cell( SKUWIDTHS[4], 5, "Item", 'B', 0,'C' )
       Cell( SKUWIDTHS[5], 5, "Description", 'B', 0 )
       Cell( SKUWIDTHS[6], 5, "Unit Price", 'B', 0,'R' )
       Cell( SKUWIDTHS[7], 5, "Ext Price", 'B', 1,'R' )
       self.SetStdFont
   end

   def add_barcode( so )
       barcode_image = "/tmp/barcode#{$$}.png"
       if so.db_pk.to_s.size < 6
	   `barcode -g1140x800 -E -n -b '#{so.db_pk}' | convert  - #{barcode_image}`
       else
	   `barcode -g1140x800 -e 'upc' -E -n -b '#{so.db_pk}' | convert  - #{barcode_image}`
       end
$stderr.puts "barcode -g1140x800 -E -n -b '#{so.db_pk}' | convert  - #{barcode_image}"
       Image( barcode_image, 80, self.addr_start_y_position+1, 30 )
       File.unlink( barcode_image )
   end

   def add_sku( sku )
       self.SetFixedFont
       Cell( SKUWIDTHS[0], 5, sku.bin, 0, 0,'L' )
       Cell( SKUWIDTHS[1], 5, sku.req, 0, 0, 'C' )
       Cell( SKUWIDTHS[2]-2, 4, '', 'B', 0, 'L' )
       Cell( 4, 5, '', 0, 0, 'L' )
       Cell( SKUWIDTHS[3]-2, 4, '', 'B', 0, 'C' )
       Cell( SKUWIDTHS[4], 5, sku.code, 0, 0, 'C' )
       Cell( SKUWIDTHS[5], 5, sku.descrip, 0, 0, 'L' )
       Cell( SKUWIDTHS[6], 5, sku.unit_price, 0, 0, 'R' )
       Cell( SKUWIDTHS[7], 5, sku.ext_price, 0, 1, 'R' )
   end

   def add_totals(x)
       self.SetLargeFont
       SetX(x)
       Cell( 45, 5, 'NonTaxable Sub:', 'T', 0, 'R' )
       Cell( 25, 5, @so.non_tax_subtotal, 'T', 1, 'R' )
       SetX(x)
       Cell( 45, 5, 'Taxable Sub:', 0, 0, 'R' )
       Cell( 25, 5, @so.taxable_subtotal, 0, 1, 'R' )
       SetX(x)
       Cell( 45, 5, 'Tax:', 0, 0, 'R' )
       Cell( 25, 5, @so.tax_amount, 0, 1, 'R' )
       SetX(x)
       Cell( 45, 5, 'Total:', 0, 0, 'R' )
       Cell( 25, 5, @so.total, 0, 1, 'R' )
   end

   def printer_command
       LocalConfig::PICKLIST_PRINTER_COMMAND
   end

   def add_footer
       super
       self.SetY(268)
       self.SetStdFont
       if @so.picked?
	   self.SetX(10)
	   Cell( 0, 6, sprintf("Picked: %s - %s %s",@so.picked_by, @so.picked_on.strftime("%m/%d/%Y") , @so.picked_on.strftime("%I:%M%p") ), 0, TO_RIGHT,ALIGN_LEFT )
       end
       if @so.shipped?
	   self.SetX(100)
	   Cell( 0, 6, sprintf("Shipped: %s - %s %s",@so.shipped_by, @so.shipped_on.strftime("%m/%d/%Y") , @so.shipped_on.strftime("%I:%M%p") ), 0, TO_RIGHT, ALIGN_RIGHT )
       end
       self.SetStdFont
   end


   def add_partial_warning( so )
       if so.partial
	   SetXY( 10, 10 )
	   self.SetXLargeFont
 	   Cell(180,6,'THIS ORDER HAS PARTIAL SHIPMENT',0,1,'C',0 )
	   self.SetStdFont
       end
   end

   def add_comments
       self.SetLargeFont
       for line in @so.comments.split("\n")
	   Cell( 0, 5, line, 0, 2 )
       end
   end

   def ending_space_needed
       30
   end

end


end


end
