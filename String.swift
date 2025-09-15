//
//  String.swift
//  SPML

extension Pattern
{

   //--------------------------------------------------------------------------
   //
   // Utility functions for string comparisons:
   
   // Fast search for substring (needle) within haystack (haystack).

   internal func fastSubstring(_ needle: String) -> Range<String.Index>?
   {
         func fastCharacter
         (
            _ ch        :Character,
            from start  :String.Index
         ) -> String.Index?
         {
             if start >= endStr
             {
                 return nil
             }

             // Fast path: single ASCII scalar
             if let scalar = ch.unicodeScalars.first,
                ch.unicodeScalars.count == 1,
                scalar.value < 0x80
             {
                 let byte = UInt8(scalar.value)
                 var i = start
                 while i < endStr
                 {
                     if haystack.utf8[i] == byte
                     {
                         return i
                     }
                     haystack.utf8.formIndex(after: &i)
                 }
                 return nil
             }

             // Fallback: full Unicode (grapheme) comparison
             return haystack[start..<endStr].firstIndex(of: ch)
         
         } // end fastCharacter


       // Begin fastSubstring:
       
       if cursor >= endStr
       {
           return nil
       }
       if needle.isEmpty
       {
           return cursor..<cursor
       }

       let nChars = needle.count
       let lead   = needle.first!

       // Single-character needle fast path
       if nChars == 1
       {
           guard let i = fastCharacter(lead, from: cursor) else { return nil }
           let end = haystack.index(after: i)
           return i..<end
       }

       // ASCII needle? (cheap check; lets us add a fast second-byte filter)
       let needleIsASCII = needle.unicodeScalars.allSatisfy { $0.value < 0x80 }
       let secondByte: UInt8? =
       {
           if needleIsASCII
           {
               var it = needle.utf8.makeIterator()
               _ = it.next()                 // skip lead
               return it.next()              // 2nd byte if any
           }
           return nil
       }()

       var scan = cursor
       while scan < endStr
       {
           // Hop to next occurrence of the lead character
           
           guard let i = fastCharacter(lead, from: scan) else
           {
               return nil
           }

           // Cheap ASCII second-byte check to prune false positives
           if let sb = secondByte
           {
               let uNext = haystack.utf8.index(after: i)
               if uNext >= endStr
               {
                   return nil
               }
               if haystack.utf8[uNext] != sb
               {
                   scan = haystack.index(after: i)
                   continue
               }
           }

           // Prefix verification (Unicode-correct)
           if haystack[i...].hasPrefix(needle)
           {
               // Only compute 'end' when we know it matches
               guard let end = haystack.index(i, offsetBy: nChars, limitedBy: endStr) else { return nil }
               return i..<end
           }

           // Advance and continue
           scan = haystack.index(after: i)
       }

       return nil
   } // end fastSubstring



   // Case insensitive version:
   
   internal func fastSubstringCI(_ needle: String) -> Range<String.Index>?
   {
       // ASCII fold: 'A'..'Z' -> 'a'..'z'
       
       @inline(__always)
       func fold(_ b: UInt8) -> UInt8
       {
           // A-Z = 65-90, set bit 5 for lowercase.
           
           return (b >= 65 && b <= 90) ? (b | 0x20) : b
       } // end fold

       // Lead-character finder with ASCII fast path.
       // Sets 'sawNonASCII' true if any non-ASCII byte is seen while scanning.

       func fastCharacterCI
       (
            _ ch        :Character,
            from start  :String.Index,
            sawNonASCII :inout Bool
       ) -> String.Index?
       {
           if start >= endStr
           {
               return nil
           }

           if let scalar = ch.unicodeScalars.first,
              ch.unicodeScalars.count == 1,
              scalar.value < 0x80
           {
               let target = fold(UInt8(scalar.value))
               var i = start
               while i < endStr
               {
                   let b = haystack.utf8[i]
                   if b >= 0x80
                   {
                       sawNonASCII = true
                       return nil
                   }
                   if fold(b) == target
                   {
                       return i
                   }
                   haystack.utf8.formIndex(after: &i)
               }
               return nil
           }

           // Non-ASCII target (rare if needle is ASCII):
           // defer to Unicode compare:
           
           if let r =
               haystack.range(
                  of       :String(ch),
                  options  :.caseInsensitive,
                  range    :start..<endStr
               )
           {
               return r.lowerBound
           }
           return nil
       
       } // end fastCharacterCI

       // ---- fastSubstringCI body ----

       if cursor >= endStr
       {
           return nil
       }
       if needle.isEmpty
       {
           return cursor..<cursor
       }

       // If the needle contains any non-ASCII, just use the Unicode-correct path
       // (proper case folding can change length, e.g., "ß" ↔ "SS").
       
       if !needle.unicodeScalars.allSatisfy({ $0.value < 0x80 })
       {
           return
            haystack.range(
               of       :needle,
               options  :.caseInsensitive,
               range    :cursor..<endStr
            )
       }

       let nChars = needle.count
       let lead   = needle.first!

       // Single-character needle
       if nChars == 1
       {
           var sawNonASCII = false
           if let i =
               fastCharacterCI(
                  lead,
                  from        :cursor,
                  sawNonASCII :&sawNonASCII
               )
           {
               let end = haystack.index(after: i)
               return i..<end
           }
           return sawNonASCII
               ?  haystack.range(
                     of       :needle,
                     options  :.caseInsensitive,
                     range    :cursor..<endStr
                  )
               :  nil
       }

       // Precompute folded second byte (cheap filter) for ASCII needles ≥ 2 bytes
       
       var secondByteFolded: UInt8?
       do
       {
           var it = needle.utf8.makeIterator()
           _ = it.next()
           if let sb = it.next()
           {
               secondByteFolded = fold(sb)
           }
       }

       var scan = cursor
       while scan < endStr
       {
           var sawNonASCII = false
           guard let i =
                  fastCharacterCI(
                     lead,
                     from        :scan,
                     sawNonASCII :&sawNonASCII
                  )
           else
           {
               return sawNonASCII
                   ? haystack.range(of: needle, options: .caseInsensitive, range: scan..<endStr)
                   : nil
           }

           // Cheap second-byte check (and Unicode bail-out if next is non-ASCII)
           
           if let sb = secondByteFolded
           {
               let uNext = haystack.utf8.index(after: i)
               if uNext >= endStr
               {
                   return nil
               }
               let bNext = haystack.utf8[uNext]
               if bNext >= 0x80
               {
                   // Could be a Unicode fold-equivalent match; defer to Unicode engine
                   
                   return
                     haystack.range(
                        of       :needle,
                        options  :.caseInsensitive,
                        range    :i..<endStr
                     )
               }
               if fold(bNext) != sb
               {
                   scan = haystack.index(after: i)
                   continue
               }
           }

           // Unicode-correct, anchored, case-insensitive prefix verify
           
           if let r =
               haystack.range(
                  of       :needle,
                  options  :[.caseInsensitive, .anchored],
                  range    :i..<endStr
               )
           {
               return r
           }

           scan = haystack.index(after: i)
       }

       return nil
   
   } // end fastSubstringCI


   //-------------------------------------------------------------------------
   
   
   //-------------------------------------------------
   //
   // s and si-
   // Matches characters:
   // s(str) matches exactly one string
   // nStr(str,n) matches exactly cnt strings
   // nTomStr(str n, m) matches minimum n strings
   //                   and maximum m strings.
   //
   // si functions ignore case:
   //
   // si(str) matches exactly one string
   // nStri(str,n) matches exactly n strings
   // nTomStri(str n, m) matches minimum n strings
   //                    and m atMost strings.
      
 
   // cmpStr-
   //
   // Compares argument against prefix at haystack[cursor].
   // Returns index after match if present, resturns nil
   // if no match.
   
   private func cmpStr(_ s: String) -> String.Index?
   {
       let end = haystack.index(cursor, offsetBy: s.count, limitedBy: endStr)
       guard let end else { return nil }

       if haystack[cursor..<end] == s {
           return end
       }
       return nil
   }
   
   // cmpStrCI-
   // Same thing, but case insensitive.
   
   private func cmpStrCI(_ s: String) -> String.Index?
   {
       guard let end = haystack.index(cursor, offsetBy: s.count, limitedBy: endStr) else
       {
           return nil
       }

       let slice = haystack[cursor..<end]
       if slice.compare(s, options: .caseInsensitive) == .orderedSame
       {
           return end
       }
       return nil
   }

 
   /**
   s(\_:\_: )->Bool --
   Matches a string at the current cursor position.
   
   - parameter str: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  s( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */

   @inline( __always )
   public final func s
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      let matchPosn = cmpStr( str )
      var result    = matchPosn != nil
      if result
      {
         cursor = matchPosn!
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end s
   
 
   /**
   s_peek(\_:\_: )->Bool --
   Matches a string at the current cursor position. Does not consume matched characters.
   
   - parameter str: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  s_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */

   public final func s_peek
   (
      _ str    :String,
       _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if cmpStr( str ) != nil
      {
         cursor = saveStart
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end s_peek
   
   

 
   /**
   s(\_:capture:\_: )->Bool --
   Matches a string at the current cursor position. Captures matched text.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  s( str, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */
   
   public final func s
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      let matchPosn = cmpStr( str )
      var result    = matchPosn != nil
      if result
      {
         cursor = matchPosn!
         capture.s = haystack[saveStart..<cursor]
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end s

 
   /**
   s_peek(\_:capture:\_: )->Bool --
   Matches a string at the current cursor position. Does not consume matched characters.
   Captures matched characters.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  s_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */

   public final func s_peek
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      let matchPosn = cmpStr( str )
      var result    = matchPosn != nil
      if result
      {
         cursor = saveStart
         capture.s = haystack[saveStart..<matchPosn!]
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end s_peek (capturing)


   /**
   si(\_:\_: )->Bool --
   Matches a string at the current cursor position (case insenstive).
   
   - parameter str: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  si( str  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */
 

   public final func si
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      let matchPosn = cmpStrCI( str )
      var result    = matchPosn != nil
      if result
      {
         cursor = matchPosn!
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end si
   


   /**
   si(\_:\_: )->Bool --
   Matches a string at the current cursor position (case insenstive). Captured matched characters.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  si( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */
   
   public final func si
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      let matchPosn = cmpStrCI( str )
      var result    = matchPosn != nil
      if result
      {
         cursor = matchPosn!
         capture.s = haystack[saveStart..<cursor]
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end si (capturing)


   /**
   si_peek(\_:\_: )->Bool --
   Matches a string at the current cursor position. Does not consume matched characters.
   Case insensitive match.
   
   - parameter str: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  si_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */

   public final func si_peek
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if cmpStrCI( str ) != nil
      {
         cursor = saveStart
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end si_peek


   /**
   si_peek(\_:capture:\_: )->Bool --
   Matches a string at the current cursor position. Does not consume matched characters.
   Captures matched characters. Case insensitive match.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  si_peek( str, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */

   public final func si_peek
   (
      _ str          :String,
      capture        :RefSubstring,
       _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      let matchPosn = cmpStrCI( str )
      var result    = matchPosn != nil
      if result
      {
         cursor = saveStart
         capture.s = haystack[saveStart..<matchPosn!]
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end si_peek (capturing)
   
   
   //-----------------------------------------------------------------------
   
   /**
   nTomStr(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a string.
   
   - parameter str: String; The string to match.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStr( str, n:n, m:m  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   public final func nTomStr // Eager version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStr, expected 0<=n<=m" )
      let saveStart        = cursor
      let saveEnd          = endStr
      var strCnt     :Int  = 0
      var fence      :Int  = 0
      var result     :Bool = true // Default if n==0
      let len        :Int  = str.count

      // Make sure we match at least
      // n strings:

      if n > 0
      {
         repeat
         {
            let end = cmpStr( str )
            result = end != nil
            if result
            {
               cursor = end!
               strCnt = strCnt + 1
            }
         } while result && strCnt < n
      } // endif n>0
      
      // If we fail to match at least n copies of the string,
      // then return failure:
      
      if !result
      {
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }

      // fence specifies the number of strings
      // that must remain when backtracking occurs:
      
      fence = strCnt
      
      // Handle eager matching here:
      
      // If we matched at least n strings, see
      // if we can match up to m additional strings:
      
      if result
      {
         if n < m    // n==m is a special case, handled above
         {
            repeat
            {
                  let end = cmpStr( str )
                  result = end != nil
                  if result
                  {
                     cursor = end!
                     strCnt = strCnt + 1
                  }
            } while result && strCnt < m
            result = true // Because we've match at least n so far.
         } // endif n<m
                    
         // If we are not consuming, backtracking doesn't
         // make sense. Just accept match of up to m strings:
         
         if result
         {
            // If we've matched at least n strings, things
            // are looking good so far...
            
           repeat
            {
               // Match the pattern following nTomStr;
               // If it fails, we made need to backtrack
               // to as few as n matched strings:
               
               result = tailGate( tail )
               if !result
               {
                  // backtracking has to occur:
                  
                  strCnt -= 1
                  if strCnt >= fence
                  {
                     addCursor( -len )
                  } // endif
               } // endif !result
            } while !result && strCnt >= fence
            
         } // endif result
      } // endif result
      result = result && strCnt >= fence && !failFence

      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end nTomStr
   
 
   /**
   nTomStr_lazy(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a string.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStr_lazy( str, n:n, m:m  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
         For lazy evaluation, after matching n strings, it calls the trailing closure and matches up
         to m strings as backtracking occurs.
   */
 
   public final func nTomStr_lazy // Match minimum n and at most m strings
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStr_lazy, expected 0<=n<=m" )
      
      let saveStart        = cursor
      let saveEnd          = endStr
      var strCnt     :Int  = 0
      var result     :Bool = true // Default if n==0

      // Make sure we match at least
      // n strings (done for both
      // eager and lazy matching):

      if n > 0
      {
         repeat
         {
            let end = cmpStr( str )
            result = end != nil
            if result
            {
               cursor = end!
               strCnt = strCnt + 1
            }
         } while result && strCnt < n
      } // endif n>0
      
      // If we fail to match at least n copies of the string,
      // then return failure:
      
      if !result
      {
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }

      // Handle lazy matching here:

      repeat
      {
         // Match the pattern following nTomStr;
         // If it fails, we need to try matching
         // another string using nTomStr:

         result = tailGate( tail )
         if result
         {
            break
         }
        
         // If the closure failed and has backtracked
         // here, see if we can consume another string:
         
         if strCnt <= m
         {
            // Code can match up to m strings.
            
            let end = cmpStr( str )
            result = end != nil
            if result
            {
               cursor = end!
               strCnt = strCnt + 1
            }
         } // endif strCnt
      } while result && strCnt <= m
      result = result && strCnt <= m
      
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end nTomStr_lazy
   
 
   /**
   nTomStr_peek(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a string. Does not consume matched characters.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStr_peek( str, n:n, m:m  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStr_peek // Match minimum n and at most m strings
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStr_peek, expected 0<=n<=m" )
      let saveStart = cursor
      
         // Helper, to reset cursor:
   
         func tail2()->Bool
         {
            cursor = saveStart
            
            return tailGate( tail )
         }
         
      return nTomStr( str, n:n, m:m, tail2 )

   } // end nTomStr_peek
   
   /**
   nTomStr(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a string.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStr( str, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStr // Capturing version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            return tailGate( tail )
         }

      return nTomStr( str, n:n, m:m, tail2 )
      
   } // end nTomStr (capturing)
   
   /**
   nTomStr_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a string. Lazy evaluation.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStr( str, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStr_lazy // Capturing version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            return tailGate( tail )
         }

      return nTomStr_lazy( str, n:n, m:m, tail2 )
      
   } // end nTomStr_lazy (capturing)
   
   /**
   nTomStr_peek(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a string. Captures matched chars but does not consume them.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStr_peek( str, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStr_peek // Capturing version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStr_peek, expected 0<=n<=m" )
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            cursor  = saveStart
            return tailGate( tail )
         }

      return nTomStr( str, n:n, m:m, tail2 )
      
   } // end nTomStr_peek
               


   
   //-----------------------------------------------------------------------
   
   /**
   nTomStri(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a string. Case insensitive.
   
   - parameter str: String; The string to match.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStr( str, n:n, m:m  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   public final func nTomStri // Eager version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStri, expected 0<=n<=m" )
      let saveStart        = cursor
      let saveEnd          = endStr
      var strCnt     :Int  = 0
      var fence      :Int  = 0
      var result     :Bool = true // Default if n==0
      let len        :Int  = str.count

      // Make sure we match at least
      // n strings:

      if n > 0
      {
         repeat
         {
            let end = cmpStrCI( str )
            result = end != nil
            if result
            {
               cursor = end!
               strCnt = strCnt + 1
            }
         } while result && strCnt < n
      } // endif n>0
      
      // If we fail to match at least n copies of the string,
      // then return failure:
      
      if !result
      {
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }

      // fence specifies the number of strings
      // that must remain when backtracking occurs:
      
      fence = strCnt
      
      // Handle eager matching here:
      
      // If we matched at least n strings, see
      // if we can match up to m additional strings:
      
      if result
      {
         if n < m    // n==m is a special case, handled above
         {
            repeat
            {
                  let end = cmpStrCI( str )
                  result = end != nil
                  if result
                  {
                     cursor = end!
                     strCnt = strCnt + 1
                  }
            } while result && strCnt < m
            result = true // Because we've match at least n so far.
         } // endif n<m
                    
         // If we are not consuming, backtracking doesn't
         // make sense. Just accept match of up to m strings:
         
         if result
         {
            // If we've matched at least n strings, things
            // are looking good so far...
            
           repeat
            {
               // Match the pattern following nTomStr;
               // If it fails, we made need to backtrack
               // to as few as n matched strings:
               
               result = tailGate( tail )
               if !result
               {
                  // backtracking has to occur:
                  
                  strCnt -= 1
                  if strCnt >= fence
                  {
                     addCursor( -len )
                  } // endif
               } // endif !result
            } while !result && strCnt >= fence
            
         } // endif result
      } // endif result
      result = result && strCnt >= fence && !failFence

      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end nTomStri
   
 
   /**
   nTomStri_lazy(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a string. Case insensitive.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStri_lazy( str, n:n, m:m  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
         For lazy evaluation, after matching n strings, it calls the trailing closure and matches up
         to m strings as backtracking occurs.
   */
 
   public final func nTomStri_lazy // Match minimum n and at most m strings
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStri_lazy, expected 0<=n<=m" )
      let saveStart        = cursor
      let saveEnd          = endStr
      var strCnt     :Int  = 0
      var result     :Bool = true // Default if n==0

      // Make sure we match at least
      // n strings (done for both
      // eager and lazy matching):

      if n > 0
      {
         repeat
         {
            let end = cmpStrCI( str )
            result = end != nil
            if result
            {
               cursor = end!
               strCnt = strCnt + 1
            }
         } while result && strCnt < n
      } // endif n>0
      
      // If we fail to match at least n copies of the string,
      // then return failure:
      
      if !result
      {
         return restoreIndexes(
            result,
            saveStart,
            saveEnd
         )
      }

      // Handle lazy matching here:

      repeat
      {
         // Match the pattern following nTomStr;
         // If it fails, we need to try matching
         // another string using nTomStr:

         result = tailGate( tail )
         if result
         {
            break
         }
        
         // If the closure failed and has backtracked
         // here, see if we can consume another string:
         
         if strCnt <= m
         {
            // Code can match up to m strings.
            
            let end = cmpStrCI( str )
            result = end != nil
            if result
            {
               cursor = end!
               strCnt = strCnt + 1
            }
         } // endif strCnt
      } while result && strCnt <= m
      result = result && strCnt <= m
      
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // end nTomStri_lazy
   
 
   /**
   nTomStri_peek(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a string. Does not consume matched characters. Case insensitive
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStri_peek( str, n:n, m:m  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStri_peek // Match minimum n and at most m strings
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStri_peek, expected 0<=n<=m" )
      let saveStart = cursor
      
         // Helper, to reset cursor:
   
         func tail2()->Bool
         {
            cursor = saveStart
            
            return tailGate( tail )
         }
         
      return nTomStri( str, n:n, m:m, tail2 )

   } // end nTomStri_peek
   
   /**
   nTomStri(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a string. Case insensitive. Captures matched text.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStri( str, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStri // Capturing version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            return tailGate( tail )
         }

      return nTomStri( str, n:n, m:m, tail2 )
      
   } // end nTomStri (capturing)
   
   /**
   nTomStri_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a string. Case insensitive. Captures matched text. Lazy evaluation.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStri( str, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStri_lazy // Capturing version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            return tailGate( tail )
         }

      return nTomStri_lazy( str, n:n, m:m, tail2 )
      
   } // end nTomStri_lazy (capturing)
   
   /**
   nTomStri_peek(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a string. Captures matched chars but does not consume them.
   Case insensitive.
   
   - parameter str: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter n: Int; Minimum number of strings to match.
   - parameter m: Int; Maximum number of strings to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomStri_peek( str, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m strings.
         Begins by matching n strings. Then, for eager evaluation, it matches
         up to the mth string (backing off when backtracking occurs).
   */
 
   @inline( __always )
   public final func nTomStri_peek // Capturing version
   (
      _ str          :String,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      assert( n>=0 && m>=0 && n<=m, "nTomStri_peek, expected 0<=n<=m" )
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            cursor  = saveStart
            return tailGate( tail )
         }

      return nTomStri( str, n:n, m:m, tail2 )
      
   } // end nTomStri_peek
               
         
   //------------------------------------------------------------------------
   
   /**
   zeroOrOneStr(\_:\_: )->Bool --
   Optionally matches a string
   
   - parameter s: String; The string to match.
   - parameter howAggressive:MatchType; .eager or .lazy to control how function matches.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStr( s  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneStr
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr(
                  s,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneStr
   
   /**
   zeroOrOneStr_lazy(\_:\_: )->Bool --
   Optionally matches a string. Lazy evaluation.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStr( s ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneStr_lazy
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_lazy(
                  s,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneStr_lazy
   
   
   
   /**
   zeroOrOneChar_peek(\_:\_: )->Bool --
   Optionally matches a character. Does not consume matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */

   @inline( __always )
   public final func zeroOrOneStr_peek
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_peek(
                  s,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneStr_peek
         
   /**
   zeroOrOneStr(\_:capture:\_: )->Bool --
   Optionally matches a string.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStr( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneStr
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr(
                  s,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneStr
         
   /**
   zeroOrOneStr_lazy(\_:capture:\_: )->Bool --
   Optionally matches a character. Lazy evaluation
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStr_lazy( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneStr_lazy
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_lazy(
                  s,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneStr_lazy
         
   /**
   zeroOrOneStr_peek(\_:capture:\_: )->Bool --
   Optionally matches a string. Does not consume matched characters.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStr_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */

   @inline( __always )
   public final func zeroOrOneStr_peek
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_peek(
                  s,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneStr_peek
         

  
   //--------------------------------------------------------------------------
   
   /**
   zeroOrOneStri(\_:\_: )->Bool --
   Optionally matches a string. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStri( s  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */

   // This is probably called often
   // enough that it should be
   // expanded out (expand call to
   // nTomStr). Future optimization.
   
   @inline( __always )
   public final func zeroOrOneStri
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri(
                  s,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneStri
   
   /**
   zeroOrOneStri_lazy(\_:howAggresive:\_: )->Bool --
   Optionally matches a string. Lazy evaluation. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStri_lazy( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneStri_lazy
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_lazy(
                  s,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneStri
   
   /**
   zeroOrOneStri_peek(\_:\_: )->Bool --
   Optionally matches a string. Does not consume matched characters. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStr_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */

   @inline( __always )
   public final func zeroOrOneStri_peek
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_peek(
                  s,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneStri_peek
         
   /**
   zeroOrOneStri(\_:capture:\_: )->Bool --
   Optionally matches a string.  Case insensitive.
   - parameter s: String; The string to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStri( s, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneStri
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri(
                  s,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneStri
         
   /**
   zeroOrOneStri_lazy(\_:capture:\_: )->Bool --
   Optionally matches a string. Lazy evaluation. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStri_lazy( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneStri_lazy
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_lazy(
                  s,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneStri_lazy
         
   /**
   zeroOrOneStri_peek(\_:capture:\_: )->Bool --
   Optionally matches a string. Does not consume matched characters. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneStr_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */

   @inline( __always )
   public final func zeroOrOneStri_peek
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_peek(
                  s,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneStri_peek
         


   //--------------------------------------------------------------------------
   
      
   /**
   zeroOrMoreStr(\_:\_: )->Bool --
   Optionally matches zero or more strings.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStr( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStr
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr(
                  s,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreStr
    
      
   /**
   zeroOrMoreStr_lazy(\_:\_: )->Bool --
   Optionally matches zero or more strings. Lazy matching.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStr_lazy( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStr_lazy
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_lazy(
                  s,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreStr_lazy
    
   /**
   zeroOrMoreStr_lazy(\_:capture:\_: )->Bool --
   Optionally matches zero or more strings. Lazy matching.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStr_lazy( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStr_lazy
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_lazy(
                  s,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreStr_lazy
    
   /**
   zeroOrMoreStr_peek(\_:\_: )->Bool --
   Optionally matches zero or more strings. Does not consume matched characters.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStr_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStr_peek
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_peek(
                  s,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreStr_peek
               
   /**
   zeroOrMoreStr(\_:capture:\_: )->Bool --
   Optionally matches zero or more strings. Captures matched text.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStr( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreStr
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomStr(
               s,
               n              :0,
               m              :Int.max,
               capture        :capture,
               tail
         )
   } // end zeroOrMoreStr
   
    
   /**
   zeroOrMoreStr_peek(\_:capture:\_: )->Bool --
   Optionally matches zero or more strings. Does not consume matched characters.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStr_peek( str, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStr_peek
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomStr_peek(
               s,
               n              :0,
               m              :Int.max,
               capture        :capture,
               tail
         )
   } // end zeroOrMoreStr_peek
   

   
      
   /**
   zeroOrMoreStri(\_:\_: )->Bool --
   Optionally matches zero or more strings. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStri( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStri
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri(
                  s,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreStri
    
      
   /**
   zeroOrMoreStri_lazy(\_:\_: )->Bool --
   Optionally matches zero or more strings. Lazy matching. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStri_lazy( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStri_lazy
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_lazy(
                  s,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreStri_lazy
    
   /**
   zeroOrMoreStri_lazy(\_:capture:\_: )->Bool --
   Optionally matches zero or more strings. Lazy matching. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStri_lazy( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStri_lazy
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_lazy(
                  s,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreStri_lazy
    
   /**
   zeroOrMoreStri_peek(\_:\_: )->Bool --
   Optionally matches zero or more strings. Does not consume matched characters. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStri_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStri_peek
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_peek(
                  s,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreStri_peek
               
   /**
   zeroOrMoreStri(\_:capture:\_: )->Bool --
   Optionally matches zero or more strings. Captures matched text. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStri( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreStri
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomStri(
               s,
               n              :0,
               m              :Int.max,
               capture        :capture,
               tail
         )
   } // end zeroOrMoreStri
   
    
   /**
   zeroOrMoreStri_peek(\_:capture:\_: )->Bool --
   Optionally matches zero or more strings. Does not consume matched characters. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreStri_peek( str, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreStri_peek
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomStri_peek(
               s,
               n              :0,
               m              :Int.max,
               capture        :capture,
               tail
         )
   } // end zeroOrMoreStri_peek
 
 
   //--------------------------------------------------------------------------
   
   /**
   oneOrMoreStr(\_:\_: )->Bool --
   Optionally matches one or more strings.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStr
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr(
                  s,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreStr
                  
   /**
   oneOrMoreStr_lazy(\_:\_: )->Bool --
   Optionally matches one or more strings. Lazy matching.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr_lazy( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStr_lazy
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_lazy(
                  s,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreStr_lazy
                  
   
   /**
   oneOrMoreStr_peek(\_:\_: )->Bool --
   Optionally matches one or more strings. Does not consume matched characters.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStr_peek
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_peek(
                  s,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreStr_peek
                  
   
   /**
   oneOrMoreStr(\_:capture:\_: )->Bool --
   Optionally matches one or more strings. Captures matched characters.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStr
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr(
                  s,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreStr
   
   
   /**
   oneOrMoreStr_lazy(\_:capture:\_: )->Bool --
   Optionally matches one or more strings. Lazy matching.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr_lazy( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStr_lazy
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_lazy(
                  s,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreStr_lazy
   
   /**
   oneOrMoreStr_peek(\_:\_: )->Bool --
   Optionally matches one or more strings. Does not consume matched characters.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr_peek( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr_peek call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStr_peek
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_peek(
                  s,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreStr_peek
                  
 
 
   //----------------------------------------------------------------------
 
   /**
   oneOrMoreStri(\_:\_: )->Bool --
   Optionally matches one or more strings (case insenstive).
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStri( str ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStri
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri(
                  s,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreStri


   /**
   oneOrMoreStri_lazy(\_:\_: )->Bool --
   Optionally matches one or more strings (case insenstive). Lazy matching.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStri_lazy( str  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri_lazy call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStri_lazy
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_lazy(
                  s,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreStri_lazy

   /**
   oneOrMoreStri_peek(\_:\_: )->Bool --
   Optionally matches one or more strings. Does not consume matched characters. Case insensitive.
   
   - parameter s: String; The string to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr_peek( str  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStr_peek call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStri_peek
   (
      _ s            :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_peek(
                  s,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreStri_peek
                     
   
   /**
   oneOrMoreStri(\_:capture\_: )->Bool --
   Optionally matches one or more strings (case insenstive). Captures matched text.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStri( str, capture:capture ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri call with n=0 and m=Int.max.
   */
      
   @inline( __always )
   public final func oneOrMoreStri
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri(
                  s,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreStri
                     
   
   /**
   oneOrMoreStri_lazy(\_:capture\_: )->Bool --
   Optionally matches one or more strings (case insenstive). Captures matched text. Lazy matching.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStri_lazy( str, capture:capture ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri call with n=0 and m=Int.max.
   */
      
   @inline( __always )
   public final func oneOrMoreStri_lazy
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_lazy(
                  s,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreStri_lazy
                     
   
   /**
   oneOrMoreStri_peek(\_:capture:\_: )->Bool --
   Optionally matches one or more strings. Does not consume matched characters. Case insensitive.
   Captures matched text.
   
   - parameter s: String; The string to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreStr_peek( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri_peek call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreStri_peek
   (
      _ s            :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_peek(
                  s,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreStri_peek


   //--------------------------------------------------------------------------
   
      
   /**
   nStr(\_:n:\_: )->Bool --
   Matches n copies of a  string
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStr( str, n:n,  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStr
   (
      _ s            :String,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr(
                  s,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nStr
   
   /**
   nStr_peek(\_:n:\_: )->Bool --
   Matches n copies of a  string. Does not consume matched text.
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStr_peek( str, n:n ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStr_peek
   (
      _ s            :String,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_peek(
                  s,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nStr_peek
                     
   // Capturing version:
   
   /**
   nStr(\_:n:capture:\_: )->Bool --
   Matches n copies of a  string. Captures matched text.
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStr( str, n:n, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStr
   (
      _ s            :String,
      n              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr(
                  s,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nStr
   
   /**
   nStr_peek(\_:n:capture:\_: )->Bool --
   Matches n copies of a  string. Does not consume matched text. Captures matched text.
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStr_peek( str, n:n, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomStr call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStr_peek
   (
      _ s            :String,
      n              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStr_peek(
                  s,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nStr_peek
                     


   //-------------------------------------------------------------------------


    /**
   nStri(\_:n:\_: )->Bool --
   Matches n copies of a string (case insensitive)
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStri( str, n:n  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStri
   (
      _ s            :String,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri(
                  s,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nStri

     
    /**
   nStri_peek(\_:n:\_: )->Bool --
   Matches n copies of a string (case insensitive). Does not consume text.
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStri_peek( str, n:n  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStri_peek
   (
      _ s            :String,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_peek(
                  s,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nStri_peek

   // Capturing Version:
   
    /**
   nStri(\_:n:capture:\_: )->Bool --
   Matches n copies of a string (case insensitive). Captures matched text.
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter capture:Substring; Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStri( str, n:n, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStri
   (
      _ s            :String,
      n              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri(
                  s,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nStri
   
    /**
   nStri_peek(\_:n:capture:\_: )->Bool --
   Matches n copies of a string (case insensitive). Does not consume text.
   Captures matched text
   
   - parameter s: String; The string to match.
   - parameter n: Int; Number of copies to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nStri_peek( str, n:n, capture:  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomStri call with n=n and m=n.
   */
   
   @inline( __always )
   public final func nStri_peek
   (
      _ s            :String,
      n              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomStri_peek(
                  s,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nStri_peek


   //-------------------------------------------------------------------------
   
   /**
   upToStr(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string. Does not actually match the specified string.
   
   - parameter str: String; The string to find.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStr( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */
               
   public final func upToStr
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstring( str )
      else
      {
         return false
      }
      cursor = range.lowerBound
      if !tailGate( tail )
      {
         cursor = saveStart
         return false
      }
      return true
   } // endupToStr

               
   /**
   upToStr_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string. Does not actually match the specified string.
   Does not consume matched text.
   
   - parameter str: String; The string to find.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStr_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */

   public final func upToStr_peek
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      guard fastSubstring( str ) != nil
      else
      {
         return false
      }
      // Don't update cursor -- peeking!
      
      return tailGate( tail )
      
   } // end upToStr_peek

   
   /**
   upToStr(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string. Does not actually match the specified string.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStr( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */
               
   public final func upToStr
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstring( str )
      else
      {
         return false
      }
      cursor = range.lowerBound
         capture.s = haystack[ saveStart..<cursor] // Don't include str
      if tailGate( tail )
      {
         return true
      }
      cursor = saveStart
      return false
      
   } // end upToStr

   
   /**
   upToStr_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string. Does not actually match the specified string.
   Does not consume matched text. Captures matched text.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStr_peek( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */

   public final func upToStr_peek
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      guard let range = fastSubstring( str )
      else
      {
         return false
      }
      
      capture.s = haystack[ saveStart..<range.lowerBound ] // Don't include str

      // Don't update cursor -- peeking!
      
      return tailGate( tail )
   } // end peekUpToStr


   //------------------------------------------------------------------------
   
   /**
   upToStri(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string (case insensitive).
   Fails if it cannot the parameter string.
   
   - parameter str: String; The string to find.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStri( str  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */
   
   public final func upToStri
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstringCI( str )
      else
      {
         return false
      }
      cursor = range.lowerBound
      if !tailGate( tail )
      {
         cursor = saveStart
         return false
      }
      return true
   } // endupToStri
  
   
   /**
   upToStri_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string. Does not actually match the specified string.
   Does not consume matched text. Case insensitive.
   
   - parameter str: String; The string to find.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStri_peek( str  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */

   public final func upToStri_peek
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      guard fastSubstringCI( str ) != nil
      else
      {
         return false
      }
      // Restore cursor -- peeking!
      
      cursor = saveStart
      return tailGate( tail )
      
   } // end upToStri_peek
  
   /**
   upToStri(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string. Does not actually match the specified string.
   Case insensitive
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStri( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */
               
   public final func upToStri
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstringCI( str )
      else
      {
         return false
      }
      capture.s = haystack[ saveStart..<range.lowerBound] // Don't include str
      cursor = range.lowerBound
      if tailGate( tail )
      {
         return true
      }
      cursor = saveStart
      return false
      
   } // end upToStri

   
   /**
   upToStri_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string. Does not actually match the specified string.
   Does not consume matched text. Captures matched text. Case insensitive.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStri_peek( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched string, only the characters up to
         the matched string.
   */

   public final func upToStri_peek
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      guard let range = fastSubstringCI( str )
      else
      {
         return false
      }
      capture.s = haystack[ saveStart..<range.lowerBound ] // Don't include str

      // Restore cursor -- peeking!
      
      cursor = saveStart
      return tailGate( tail )
   } // end peekUpToStr



   // -------------------------------------------------------------------------
   
      

   /**
   thruStr(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   
   - parameter str: String; The string to find.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStr( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function  consumes the matched string.
   */
   
   public final func thruStr
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstring( str )
      else
      {
         return false
      }
      
      cursor = range.upperBound  // Include matched string.
      
      if !tailGate( tail )
      {
         cursor = saveStart
         return false
      }
      return true
   } // end thruStr
                  
   /**
   thruStr_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   Does not consume matched text.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruStr_peek( str  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */
   
   public final func thruStr_peek
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard fastSubstring( str ) != nil
      else
      {
         return false
      }
      
      // Peeking--do not update cursor
      
      if !tailGate( tail )
      {
         cursor = saveStart
         return false
      }
      return true
   } // end thruStr_peek

 
 
   /**
   thruStr(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStr( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function  consumes the matched string.
   */
   
   public final func thruStr
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstring( str )
      else
      {
         return false
      }
      cursor = range.upperBound  // Skip over matched string.
      capture.s = haystack[ saveStart..<cursor] // Include str
      if tailGate( tail )
      {
         return true
      }
      cursor = saveStart
      return false
   } // end thruStr

   
   /**
   thruStr_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   Does not consume matched text.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruStr_peek( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */
   
   public final func thruStr_peek
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      guard let range = fastSubstring( str )
      else
      {
         return false
      }
      capture.s = haystack[ saveStart..<range.upperBound ] // Include str

      // Don't update cursor -- peeking!
      
      return tailGate( tail )
   } // end thruStr_peek


   //--------------------------------------------------------------------------
   
   /**
   thruStri(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   
   - parameter str: String; The string to find.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStri( str  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function  consumes the matched string.
   */
   
   public final func thruStri
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstringCI( str )
      else
      {
         return false
      }
      
      cursor = range.upperBound  // Include matched string.
      
      if !tailGate( tail )
      {
         cursor = saveStart
         return false
      }
      return true
   } // end thruStri
                  
   /**
   thruStri_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   Does not consume matched text.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruStri_peek( str  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   */
   
   public final func thruStri_peek
   (
      _ str          :String,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard fastSubstringCI( str ) != nil
      else
      {
         return false
      }
      
      // Peeking--do not update cursor
      
      if !tailGate( tail )
      {
         cursor = saveStart
         return false
      }
      return true
   } // end thruStri_peek

 
 
   /**
   thruStri(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToStri( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function  consumes the matched string.
   */
   
   public final func thruStri
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
      guard let range = fastSubstringCI( str )
      else
      {
         return false
      }
      capture.s = haystack[ saveStart..<range.upperBound] // Include str

      cursor = range.upperBound  // Skip over matched string.
      if tailGate( tail )
      {
         return true
      }
      cursor = saveStart
      return false
   } // end thruStri

   
   /**
   thruStri_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain string.
   Fails if it cannot the parameter string.
   Does not consume matched text.
   
   - parameter str: String; The string to find.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if str matches, and result from execution of trailing closure is also true, fails
      if str is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruStri_peek( str, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   */
   
   public final func thruStri_peek
   (
      _ str          :String,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      guard let range = fastSubstringCI( str )
      else
      {
         return false
      }
      capture.s = haystack[ saveStart..<range.upperBound ] // Include str

      // Don't update cursor -- peeking!
      
      return tailGate( tail )
   } // end thruStri_peek



   //=======================================================================
   
   // MARK: - Fixed-length look-behind over literal strings (non-consuming)

   /**
    behindStr(_:_:) -> Bool --
    Positive look-behind for a **fixed literal string** immediately **before the cursor**.
    Non-consuming: the input position is not changed.

    - parameter lit: Literal string to check immediately before the cursor.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(k) where k = lit.count (character distance from cursor).
    - Usage:  behindStr("abc") { /* only runs if the previous chars are "abc" */ true }
    - note: Compares by `==` on the slice `haystack[start..<cursor]` (case-sensitive).
    */
    
   @inline(__always)
   public final func behindStr(
      _ lit  : String,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Need exactly lit.count characters available to the left:
      
      guard let start =
         haystack.index(
            cursor,
            offsetBy : -lit.count,
            limitedBy: haystack.startIndex
         )
      else { return false }

      // Compare the slice immediately behind the cursor:
      
      let slice = haystack[start..<cursor]
      if slice == lit { return tailGate(tail) }
      return false
   }

   /**
    notBehindStr(_:_:) -> Bool --
    **Negative** look-behind for a **fixed literal string** immediately **before the cursor**.
    Non-consuming: the input position is not changed.

    - parameter lit: Literal string to check immediately before the cursor.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(k) where k = lit.count.
    - Usage:  notBehindStr("foo") { /* only runs if previous chars are not "foo" */ true }
    - note: Succeeds when `behindStr(lit)` would fail.
    */
   @inline(__always)
   public final func notBehindStr(
      _ lit  : String,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // If we can't even reach back far enough, it's *not* behind => succeed.
      guard let start = haystack.index(cursor, offsetBy: -lit.count, limitedBy: haystack.startIndex)
      else { return tailGate(tail) }

      let slice = haystack[start..<cursor]
      if slice == lit { return false }
      return tailGate(tail)
   }

   /**
    behindStri(_:_:) -> Bool --
    **Case-insensitive** positive look-behind for a **fixed literal string**
    immediately **before the cursor**. Non-consuming.

    - parameter lit: Literal string to check immediately before the cursor.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(k) where k = lit.count.
    - Usage:  behindStri("abc") { /* runs if previous chars equal "abc" ignoring case */ true }
    - note: Uses Unicode **case-insensitive** comparison on `haystack[start..<cursor]`.
    */
   @inline(__always)
   public final func behindStri(
      _ lit  : String,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      guard let start = haystack.index(cursor, offsetBy: -lit.count, limitedBy: haystack.startIndex)
      else { return false }

      let slice = haystack[start..<cursor]
      if slice.compare(lit, options: [.caseInsensitive]) == .orderedSame
      {
         return tailGate(tail)
      }
      return false
   }

   /**
    notBehindStri(_:_:) -> Bool --
    **Case-insensitive negative** look-behind for a **fixed literal string**
    immediately **before the cursor**. Non-consuming.

    - parameter lit: Literal string to check immediately before the cursor.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(k) where k = lit.count.
    - Usage:  notBehindStri("foo") { /* runs if previous chars ≠ "foo" case-insensitively */ true }
    - note: Succeeds when `behindStri(lit)` would fail.
    */
   @inline(__always)
   public final func notBehindStri(
      _ lit  : String,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      guard let start = haystack.index(cursor, offsetBy: -lit.count, limitedBy: haystack.startIndex)
      else { return tailGate(tail) }

      let slice = haystack[start..<cursor]
      if slice.compare(lit, options: [.caseInsensitive]) == .orderedSame { return false }
      return tailGate(tail)
   }


} // extension Pattern
