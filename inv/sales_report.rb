
require 'nas/pdf/ezwriter'
require 'nas/inv/sale'
require 'nas/www/cgi'
require 'nas/payment'
require 'nas/inv/sales_summary'
require 'nas/inv/sale_sku_return'
require 'nas/inv/sku_summary'
require 'nas/daily_receipts'

module NAS


module INV

class SalesReport

    def layout_sku( pdf, sku )
	pdf.ez_text( sprintf('%-15s%-65s%10s%10s%5s%10s%3s%10s',
			     sku.code,
			     sku.descrip.gsub('%',''),
			     sku.um,
			     sku.undiscounted_price.to_s,
			     sku.discount,
			     sku.price.to_s,
			     sku.qty.to_s,
			     sku.total.to_s
			     ),9 )
    end


    def layout_sale( pdf, sale )
	y_pos = pdf.ez_text( sprintf('<b>%-15s%-65s%10s%10s%7s%8s%4s%9s</b>',
				     'Code',
				     'Desc',
				     'U/M',
				     'Price',
				     'Disc',
				     'Price',
				     'Qty',
				     'Total'
				     ),9 )
	for sku in sale.skus
	    y_pos = layout_sku( pdf, sku )
	    if sku.returned?
		pdf.set_line_style(1,nil,nil,[5])
		pdf.line( 30, y_pos+4,730,y_pos+4)
		pdf.set_line_style(1,nil,nil,[])
	    end
	end

	pdf.line( 30, y_pos-5, 750, y_pos-5)
	pdf.ez_set_y( y_pos-5 )
	y_pos=pdf.ez_text( sprintf('<b>ID: %-5d Time: %-18s Account: %-8s SubTotal: %-15s Tax: %-15s Total: %-15s</b>',
				   sale.db_pk,
				   sale.occured.strftime('%d %b, %Y @ %I:%M%p'),
				   sale.customer.code,
				   sale.subtotal.to_s,
				   sale.tax.to_s,
				   sale.total.to_s ) )
	payments = sale.payments
#	if payments.size > 1
	    for payment in payments
		line =  '<b>Payment: ' + payment.name_of + '         ' + payment.amount.to_s
		if payment.change != 0
		    line += '    Change: ' + payment.change.to_s + '   Total ' + payment.total.to_s
		end
		line += '  REF# ' + payment.transaction_id if ( payment.transaction_id ) && ( ! payment.transaction_id.empty? )
		line += '</b>'
		y_pos=pdf.ez_text( line )
	    end
#	end
	pdf.ez_set_y( y_pos-15 )
    end

    def title
	@date.strftime('%d %b, %Y') + ' Sales Report for ' + LocalConfig::LOCATION_NAME
    end

    def initialize( date )
	@date = date

	@receipt = DailyReceipt.find_on_date( date )
	@sales=NAS::INV::Sale.find_on_date( date )
	@sales_summary = INV::SalesSummary.new( @sales )
	@returns_summary = INV::SKUSummary.new( Array.new )
	@returns =  INV::SaleSKUReturn.find_on_date( date )
	for ret in @returns
	    @returns_summary.add_sku( ret.sale_sku )
	end
    end


    def html
ret=<<EOT
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN">
<html>
  <head>
    <meta http-equiv="Content-Type" content="text/html;charset=ISO-8859-1">
    <title>#{title}</title>
  </head>
  <body text="#000000" bgcolor="#ffffff">
    <center>
      <h3>#{total_sales} Total Sales<br>#{title}</h3>
      <table width="100%">
	<tr>
	    <td align="center" valign="top">
	      <strong>Days Receipts</strong>
EOT
if @receipt
ret+=<<EOT
	      <table border="1">
		  <tr><th>Type</th><th>Amount</th></tr>
		  <tr><td>Check</td><td align="right">#{@receipt.checks.to_s}</td></tr>
		  <tr><td>Cash</td><td align="right">#{@receipt.cash.to_s}</td></tr>
		  <tr><td>Credit Cards</td><td align="right">#{@receipt.credit_cards.to_s}</td></tr>
		  <tr><td>Total</td><td align="right">#{@receipt.total.to_s}</td></tr>
	      </table>
EOT
else
    ret+="<br>No Totals entered"
end
ret+=<<EOT
	    </td>
	    <td align="center" valign="top">
	      <strong>Point of Sale record</strong>
	      <table border="1">
		  <tr><th>Type</th><th>Amount</th></tr>
		  <tr><td>Check</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::Check).to_s}</td></tr>
		  <tr><td>Cash</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::Cash).to_s}</td></tr>
		  <tr><td>Credit Cards</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::CreditCard).to_s}</td></tr>
		  <tr><td>Billing</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::BillingAcct).to_s}</td></tr>
		  <tr><td>Gift Certificate</td><td align="right">#{@sales_summary.amount_of_type( Payment::Method::GiftCertificate).to_s}</td></tr>
		  <tr><td>SubTotal</td><td align="right">#{@sales_summary.subtotal.to_s}</td></tr>
		  <tr><td>Tax</td><td align="right">#{@sales_summary.tax_collected.to_s}</td></tr>
		  <tr><td>Total</td><td align="right">#{@sales_summary.total.to_s}</td></tr>
		  <tr><td>Returned</td><td align="right">-#{@returns_summary.subtotal.to_s}</td></tr>
		  <tr><td>Returned Tax</td><td align="right">-#{@returns_summary.tax.to_s}</td></tr>
		  <tr><td>Total</td><td align="right">#{total_sales}</td></tr>
	      </table>
	    </td>
	  </tr>
      </table>
    </center>
  </body>
</html>
EOT
    end

    def pdf
	@pdf = make_pdf	if ! @pdf
	@pdf.ez_output
    end

    def total_sales
	(@sales_summary.total-@returns_summary.total).to_s
    end

    def make_pdf
	pdf = PDF::EZWriter.new("Letter", :landscape)
	pdf.select_font('nas/pdf/fonts/Times-Roman')
	pdf.ez_text(  title + "\n\n",
		    18, { :justification => :centre })
	if @receipt
	    deposits=Array[ Array[ 'Type','Amount' ] ]
	    deposits.push( Hash['Type'=>'Check','Amount'=>@receipt.checks.to_s ] )
	    deposits.push( Hash['Type'=>'Cash','Amount'=>@receipt.cash.to_s ] )
	    deposits.push( Hash['Type'=>'Credit Cards','Amount'=>@receipt.credit_cards.to_s ] )
	    deposits.push( Hash['Type'=>'Total','Amount'=>@receipt.total.to_s ] )
	    pdf.ez_table(deposits,{'Type'=>'Type','Amount'=>'Amount'},"Days Receipts",Hash[:fontSize=>14,:shaded=>0, :cols => Hash['Amount' => Hash[:justification => :right] ] ] )
	else
	    pdf.ez_text( "Day Was not closed out properly!\nNo End-of-Day totals were entered!\n",
			18, { :justification => :centre })
	end
	pdf.ez_set_dy( -30 )
	totals=Array[ Array[ 'Type','Amount' ] ]
	totals.push( Hash['Type'=>'Check','Amount'=>@sales_summary.amount_of_type( Payment::Method::Check).to_s ] )
	totals.push( Hash['Type'=>'Cash','Amount'=>@sales_summary.amount_of_type( Payment::Method::Cash).to_s ] )
	totals.push( Hash['Type'=>'Credit Cards','Amount'=>@sales_summary.amount_of_type( Payment::Method::CreditCard ).to_s ] )
	totals.push( Hash['Type'=>'Billing','Amount'=>@sales_summary.amount_of_type( Payment::Method::BillingAcct ).to_s ] )
	totals.push( Hash['Type'=>'Gift Certificate','Amount'=>@sales_summary.amount_of_type( Payment::Method::GiftCertificate ).to_s ] )
	totals.push( Hash['Type'=>'SubTotal','Amount'=>@sales_summary.subtotal.to_s ] )
	totals.push( Hash['Type'=>'Tax','Amount'=> @sales_summary.tax_collected.to_s ] )
	totals.push( Hash['Type'=>'Total','Amount'=>@sales_summary.total.to_s ] )
	totals.push( Hash['Type'=>'Returned','Amount'=>'-' + @returns_summary.subtotal.to_s ] )
	totals.push( Hash['Type'=>'Returned Tax','Amount'=>'-' + @returns_summary.tax.to_s ] )
	totals.push( Hash['Type'=>'Total','Amount'=> total_sales ] )
	pdf.ez_table(totals,{'Type'=>'Type','Amount'=>'Amount'},"Program Recorded",Hash[:fontSize=>14,:shaded=>0, :cols => Hash['Amount' => Hash[:justification => :right] ] ])
	pdf.ez_new_page
	pdf.select_font('nas/pdf/fonts/Courier')
	for sale in @sales
	    page_num = pdf.ez_get_current_page_number
	    pdf.start_transaction(:level)
	    layout_sale( pdf, sale )
	    if page_num != pdf.ez_get_current_page_number
		pdf.rewind_transaction(:level)
		pdf.ez_new_page
		layout_sale( pdf, sale )
	    end
	    pdf.commit_transaction(:level)
	end
	if ( ! @returns.empty? )
	    pdf.select_font('nas/pdf/fonts/Times-Roman')
	    pdf.ez_text( "Returned Items\n", 18, { :justification => :centre })
	    pdf.select_font('nas/pdf/fonts/Courier')
	    for ret in @returns
		sku = ret.sale_sku
		sale = sku.sale
		pdf.ez_text( 'Returned ' + ret.occured.strftime("%I:%M%p"), 9 )
		pdf.ez_text( 'Original Sale ID ' + sale.db_pk.to_s + ' @ ' + sale.occured.strftime("%m/%d/%Y at %I:%M%p") ,9 )
		pdf.ez_text( 'Reason   ' + ret.reason,9 )
		layout_sku( pdf, sku )
	    end
	end
	pdf
    end
end


end # module INV

end # module NAS

