import pool from "@/lib/db";
import { NextResponse } from "next/server";

export async function POST(request) {
    try{ 
        // 1. Read the JSON sent from the frontend form
        const{indexNumber, fullName, email } = await request.json();

      //2. Insert the data into postgresql using a parameterised query
      const result = await pool.query(
        `Insert into students ( index_number, full_name, email)
        values(($1, $2, $3)
        returning *`
        [indexNumber, fullName, email]
      );

      //3. Send a success response
      return NextResponse.json({ success: true, student: result.rows[0]}, {status:201});
    
    } catch(error){
        return NextResponse.json({ error: error.message},{status:500});
    }
}
