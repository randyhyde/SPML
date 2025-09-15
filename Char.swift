//
//  Char.swift
//  SPML

extension Pattern
{
   //-------------------------------------------------
   //
   // c-
   // Matches characters:
   // c(ch)             matches exactly one character.
   // peekChar( ch )    matches ch without consuming it.
   // nChar(ch,n)       matches exactly n characters.
   // nToMChar(ch n, m) matches minimum n, max m characters.
   //                   and maximum atMost characters.
   // zeroOrMoreChar( ch )  Matches zero or more chars,
   // oneOrMoreChar( ch )   Matches one or more chars.
   // upToChar( ch )    Matches all characters up to ch.
   // thruChar( ch )    Matches all characters up to and including ch.


   // Help function for case insensitive comparisons
   
   @inline( __always )
   func cmpCI(_ lhs: Character, _ rhs: Character) -> Bool
   {
       // Fast path: both single-scalar ASCII
       
       if let l = lhs.unicodeScalars.first,
          let r = rhs.unicodeScalars.first,
          lhs.unicodeScalars.count == 1,
          rhs.unicodeScalars.count == 1
       {
           let lv = l.value
           let rv = r.value
           
           // Special case for ASCII (most common):
           
           if lv < 0x80 && rv < 0x80
           {
               // ASCII case-fold: map to lowercase via bit trick
               // A-Z = 65-90; lower case is same value with
               // bit 6 set.
               
               let la = (lv >= 65 && lv <= 90) ? lv + 32 : lv
               let ra = (rv >= 65 && rv <= 90) ? rv + 32 : rv
               return la == ra
           }
       }

       // Slow path: full Unicode-aware case-insensitive compare
       
       return String(lhs).compare(String(rhs), options: .caseInsensitive) == .orderedSame
   }

      
   
   
   /**
   c(\_:\_: )->Bool --
   Matches a single character.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  c( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */


   @inline(__always)
   public final func c
   (
      _ ch   : Character,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor

      guard cursor < endStr else
      {
         return false
      }

      guard haystack[cursor] == ch else
      {
         return false
      }

      incCursor()
      if tailGate(tail)
      {
         return true
      }

      // Tail failed — restore and report failure
      cursor = start
      return false
   }


   /**
   c_peek(\_:\_: )->Bool --
   Peeks one character ahead to match a character, without consuming it during the match.
   
    - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  peekChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */



   @inline(__always)
   public final func c_peek
   (
      _ ch   : Character,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      guard cursor < endStr else
      {
         return false
      }

      guard haystack[cursor] == ch else
      {
         return false
      }

      // Peek only; do not advance cursor
      
      return tailGate(tail)
   }



   /**
   c(\_:capture:\_: )->Bool --
   Matches a single character. Captures it.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  c( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function has a blatently lousy name because it gets called so often.
   */
   
  

   public final func c
   (
      _ ch       : Character,
      capture    : RefSubstring,
      _ tail     : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor

      guard cursor < endStr else
      {
         return false
      }

      guard haystack[cursor] == ch else
      {
         return false
      }

      capture.s = haystack[cursor...cursor]
      incCursor()

      if tailGate(tail)
      {
         return true
      }

      // Tail failed — restore and report failure
      
      cursor = start
      return false
   }



   /**
   c_peek(\_:capture:\_: )->Bool --
   Peeks one character ahead to match a character, without consuming it during the match. Captures
   the matched character.
   
   - parameter capture: Capture matched character here.
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  peekChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */
   
   
   public final func c_peek
   (
      _ ch       : Character,
      capture    : RefSubstring,
      _ tail     : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      
      guard cursor < endStr else
      {
         return false
      }

      guard haystack[cursor] == ch else
      {
         return false
      }

      // Peek only; do not advance cursor
      
      capture.s = haystack[saveStart...saveStart]
      return tailGate(tail)
   }

   
   
   /**
   ci(\_:\_: )->Bool --
   Matches a single character (case insenstive)
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches the character and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(1), dependent on the length of the match string.
   - Usage:  ci( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Another blatently bad name, just because this function gets called so often.
   */


//   public final func ci
//   (
//      _ ch        :Character,
//      _ tail      :PatClosure = {true}
//   )->Bool
//   {
//      let saveStart  = cursor
//      let saveEnd    = endStr
//      var result     = cmpCI(ch, haystack[ cursor ] )
//      if result
//      {
//         incCursor()
//         result = tailGate( tail )
//      }
//      return restoreIndexes(
//         result,
//         saveStart,
//         saveEnd
//      )
//   } // end ci

   @inline(__always)
   public final func ci
   (
      _ ch   : Character,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor

      guard cursor < endStr else
      {
         return false
      }

      guard cmpCI(ch, haystack[cursor]) else
      {
         return false
      }

      incCursor()
      if tailGate(tail)
      {
         return true
      }

      // Tail failed — restore and report failure
      cursor = start
      return false
   }

   

   /**
   ci(\_:capture:\_: )->Bool --
   Matches a single character (case insenstive). Captures the character.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches the character and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(1), dependent on the length of the match string.
   - Usage:  ci( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Another blatently bad name, just because this function gets called so often.
   */
   

   
   @inline(__always)
   public final func ci
   (
      _ ch       : Character,
      capture    : RefSubstring,
      _ tail     : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor
      
      guard cursor < endStr else
      {
         return false
      }

      guard cmpCI(ch, haystack[cursor]) else
      {
         return false
      }

      // Consume the matched character
      
      incCursor()
      capture.s = haystack[start..<cursor]
      return tailGate(tail)
   }

   
   /**
   ci_peek(\_:\_: )->Bool --
   Peeks one character ahead to match a character, without consuming it during the match using a
   case insensitive comparison.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  ci_peek( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   */

   @inline(__always)
   public final func ci_peek
   (
      _ ch   : Character,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      guard cursor < endStr else
      {
         return false
      }

      guard cmpCI(ch, haystack[cursor]) else
      {
         return false
      }

      // Leave cursor alone, peek only; do not consume.
      
      return tailGate(tail)
   }

   
   /**
    ci_peek(\_:\_: )->Bool --
    Peeks one character ahead to match a character, without consuming it during the match using a
    case insensitive comparison.
    
    - parameter ch: Character; The character to match.
    - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
    - parameter capture: Substring; Receives captured character.
    - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
    - Author: Randall Hyde
    - Complexity: O(1).
    - Usage:  ci_peek( ch  ){ additional pattern matching functions }
    - note: This is a case insensitive comparison.
    */


   
   @inline(__always)
   public final func ci_peek
   (
      _ ch       : Character,
      capture    : RefSubstring,
      _ tail     : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      guard cursor < endStr else
      {
         return false
      }

      guard cmpCI(ch, haystack[cursor]) else
      {
         return false
      }

      capture.s = haystack[saveStart...saveStart]
      return tailGate( tail )
   }

   
   //-------------------------------------------------------------------------
   
   /**
   nTomChar(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a chracter
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar( ch, n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */
   

   
   public final func nTomChar
   (
      _ ch   : Character,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Require 0 ≤ n ≤ m
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomChar: requires 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }
            return haystack[cursor] == ch
         }

      var count = 0

      // 1) Consume at least n copies of `ch`
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Greedily extend up to m total
      
      while count < m, hit()
      {
         incCursor()
         count &+= 1
      }

      // 3) Try the tail; backtrack down to n if needed
      
      var ok = false
      while true
      {
         if tailGate(tail)
         {
            ok = true
            break
         }
         if count <= n
         {
            break
         }
         count &-= 1
         decCursor()
      }

      ok = ok && !failFence
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   
   /**
   nTomChar_lazy(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a chracter. Lazy evaluation.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar_lazy( ch, n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */
   
   
   
   public final func nTomChar_lazy
   (
      _ ch   : Character,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Require 0 ≤ n ≤ m
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomChar_lazy: requires 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }
            return haystack[cursor] == ch
         }

      var count = 0

      // 1) Consume at least n copies
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Lazy: try tail first; if it fails,
      //    consume one more (up to m), then try again
      
      var ok = false
      while true
      {
         ok = tailGate(tail)
         if ok {break}
         // If we’ve reached m or can’t match another char, stop
         
         guard count < m, hit() else
         {
            break
         }

         incCursor()
         count &+= 1
      }
      ok = ok && count >= n && count <= m && !failFence
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   
   /**
   nTomChar_peek(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character. Eager evaluation only applies to peeking.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar_peek( ch, n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */

   
   public final func nTomChar_peek
   (
      _ ch   : Character,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // m kept for symmetry; peek only verifies ≥ n
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomChar_peek: requires 0 ≤ n ≤ m")

         @inline(__always)
         func hit(at i: String.Index) -> Bool
         {
            guard i < endStr else
            {
               return false
            }
            return haystack[i] == ch
         }

      var i = cursor
      var count = 0

      // Ensure at least n matches are possible without consuming
      while count < n
      {
         guard hit(at: i) else
         {
            return false
         }
         i = haystack.index(after: i)
         count &+= 1
      }

      // Peek only; do not advance cursor. Tail runs from current cursor.
      
      return tailGate(tail)
   }



   /**
   nTomChar(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a chracter. Captures matched characters. Eager evaluation
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar( ch, n:n, m:m, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inline( __always )
   public final func nTomChar
   (
      _ ch           :Character,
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

      return nTomChar( ch, n:n, m:m, tail2 )
         
   } // end nTomChar
   
   /**
   nTomChar_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a chracter. Captures matched characters. Lazy evaluation
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar_lazy( ch, n:n, m:m, capture:capture ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Matches up to m only if backtracking occurs.
   */
   
   @inline( __always )
   public final func nTomChar_lazy
   (
      _ ch           :Character,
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
            return tailGate(tail)
         }

      return nTomChar_lazy( ch, n:n, m:m, tail2 )
         
   } // end nTomChar_lazy
   
   
   /**
   nTomChar_peek(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character. Eager evaluation only applies to peeking.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar_peek( ch, n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   


   public final func nTomChar_peek
   (
      _ ch       : Character,
      n          : Int,
      m          : Int,
      capture    : RefSubstring,
      _ tail     : PatClosure = { true }
   ) -> Bool
   {
      // For capture: verify ≥ n are possible,
      // then greedily extend up to m (no consumption)
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomChar_peek (capture): requires 0 ≤ n ≤ m")

         @inline(__always)
         func hit(at i: String.Index) -> Bool
         {
            guard i < endStr else
            {
               return false
            }
            return haystack[i] == ch
         }

      let start = cursor
      var i = start
      var count = 0

      // Ensure at least n matches are possible without consuming
      
      while count < n
      {
         guard hit(at: i) else
         {
            return false
         }
         i = haystack.index(after: i)
         count &+= 1
      }

      // Eagerly extend up to m total (still peeking)
      
      while count < m, hit(at: i)
      {
         i = haystack.index(after: i)
         count &+= 1
      }

      // Capture the would-be matched slice (could be empty if n == 0)
      
      if count == 0
      {
         capture.s = haystack[start..<start]   // Empty string
      }
      else
      {
         let last = haystack.index(before: i)
         capture.s = haystack[start...last]
      }

      // Peek only; do not advance cursor. Tail runs from current cursor.
      
      return tailGate(tail)
   }


  
   /**
   nTomChari(\_:\_: )->Bool --
   Matches between n and m copies of a chracter (case insensitive)
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChari( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */


    public final func nTomChari
   (
      _ ch   : Character,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Require 0 ≤ n ≤ m
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomChari: requires 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }
            return cmpCI(ch, haystack[cursor])
         }

      var count = 0

      // 1) Consume at least n case-insensitive matches of `ch`
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Greedily extend up to m total
      
      while count < m, hit()
      {
         incCursor()
         count &+= 1
      }

      // 3) Try the tail; backtrack down to n if needed
      
      var ok = false
      while true
      {
         if tailGate(tail)
         {
            ok = true
            break
         }
         if count <= n
         {
            break
         }
         count &-= 1
         decCursor()
      }

      ok = ok && !failFence
      return restoreIndexes(ok, saveStart, saveEnd)
   }

      
   /**
   nTomChari_lazy(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a chracter. Lazy evaluation. Case insensitive comparison.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar_lazy( ch, n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */

   public final func nTomChari_lazy
   (
      _ ch   : Character,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Require 0 ≤ n ≤ m
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomChari_lazy: requires 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }
            return cmpCI(ch, haystack[cursor])
         }

      var count = 0

      // 1) Consume at least n case-insensitive matches
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Lazy: try tail first; if it fails,
      //    consume one more (up to m), then try again
      
      var ok = false
      while true
      {
         if tailGate(tail)
         {
            ok = true
            break
         }

         // If we've reached m or can't match another, stop
         
         guard count < m, hit() else
         {
            break
         }

         incCursor()
         count &+= 1
      }

      ok = ok && count >= n && count <= m && !failFence
      return restoreIndexes(ok, saveStart, saveEnd)
   }

   
   
   /**
   nTomChari_peek(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character. Eager evaluation only applies to peeking.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChar_peek( ch, n:n, m:m ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Matches minimum n and maximum m characters.
   */

   public final func nTomChari_peek
   (
      _ ch   : Character,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // m kept for symmetry with the consuming version;
      // for peek we only verify ≥ n
      assert(n >= 0 && m >= 0 && n <= m, "nTomChari_peek: requires 0 ≤ n ≤ m")

         @inline(__always)
         func hit(at i: String.Index) -> Bool
         {
            guard i < endStr else
            {
               return false
            }
            return cmpCI(ch, haystack[i])
         }

      var i = cursor
      var count = 0

      // Ensure at least n case-insensitive matches are
      // possible (no consumption)
      
      while count < n
      {
         guard hit(at: i) else
         {
            return false
         }
         i = haystack.index(after: i)
         count &+= 1
      }

      // Peek only; do not advance cursor. Tail runs from current cursor.
      return tailGate(tail)
   }



   /**
   nTomChari(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a chracter (case insensitive)
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChari( ch, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */
   
   @inline( __always)
   public final func nTomChari
   (
      _ ch       : Character,
      n          : Int,
      m          : Int,
      capture    : RefSubstring,
      _ tail     : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor

      // Tail wrapper to capture the consumed run on success
      func tail2() -> Bool
      {
         capture.s = haystack[saveStart..<cursor]
         return tailGate(tail)
      }

      return nTomChari(ch, n: n, m: m, tail2)
   }

   /**
   nTomChari_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a chracter (case insensitive). Lazy evalution.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChari( ch, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */
   
   public final func nTomChari_lazy
   (
      _ ch           :Character,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure   = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s = haystack[saveStart..<cursor]
            return tailGate(tail)
         }

      return nTomChari_lazy( ch, n:n, m:m, tail2 )
         
   } // end nTomChari_lazy
         
  
   
   /**
   nTomChari_peek(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a chracter (case insensitive). Lazy evalution. Does not
   consume matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter capture:Substring; Places matched character here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomChari_peek( ch, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */

   public final func nTomChari_peek
   (
      _ ch           :Character,
      n              :Int,
      m              :Int,
      capture        :RefSubstring,
      _ tail         :PatClosure   = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s = haystack[saveStart..<cursor]
            cursor = saveStart
            return tailGate(tail)
         }

      return nTomChari( ch, n:n, m:m, tail2 )
         
   } // end nTomChari_peek (capturing)
         


   //--------------------------------------------------------------------------
   
   /**
   zeroOrOneChar(\_:howAggresive:\_: )->Bool --
   Optionally matches a character
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */

   // This is probably called often
   // enough that it should be
   // expanded out (expand call to
   // nTomChar). Future optimization.
   
   @inline( __always )
   public final func zeroOrOneChar
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneChar
   
   /**
   zeroOrOneChar_lazy(\_:howAggresive:\_: )->Bool --
   Optionally matches a character. Lazy evaluation.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChar_lazy( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneChar_lazy
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_lazy(
                  ch,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneChar
   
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
   public final func zeroOrOneChar_peek
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneChar_peek
         
   /**
   zeroOrOneChar(\_:capture:\_: )->Bool --
   Optionally matches a character
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneChar
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneChar
         
   /**
   zeroOrOneChar_lazy(\_:capture:\_: )->Bool --
   Optionally matches a character. Lazy evaluation
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChar_lazy( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneChar_lazy
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_lazy(
                  ch,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneChar_lazy
         
   /**
   zeroOrOneChar_peek(\_:capture:\_: )->Bool --
   Optionally matches a character. Does not consume matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */

   @inline( __always )
   public final func zeroOrOneChar_peek
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneChar_peek
         

  
   //--------------------------------------------------------------------------
   
   /**
   zeroOrOneChari(\_:\_: )->Bool --
   Optionally matches a character. Case insensitive.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChari( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */

   // This is probably called often
   // enough that it should be
   // expanded out (expand call to
   // nTomChar). Future optimization.
   
   @inline( __always )
   public final func zeroOrOneChari
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneChari
   
   /**
   zeroOrOneChari_lazy(\_:howAggresive:\_: )->Bool --
   Optionally matches a character. Lazy evaluation. Case insensitive.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChari_lazy( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneChari_lazy
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_lazy(
                  ch,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneChari
   
   /**
   zeroOrOneChari_peek(\_:\_: )->Bool --
   Optionally matches a character. Does not consume matched characters. Case insensitive.
   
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
   public final func zeroOrOneChari_peek
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_peek(
                  ch,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneChari_peek
         
   /**
   zeroOrOneChari(\_:capture:\_: )->Bool --
   Optionally matches a character.  Case insensitive.
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChari( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneChari
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneChari
         
   /**
   zeroOrOneChari_lazy(\_:capture:\_: )->Bool --
   Optionally matches a character. Lazy evaluation. Case insensitive.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChari_lazy( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */

   @inline( __always )
   public final func zeroOrOneChari_lazy
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_lazy(
                  ch,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneChari_lazy
         
   /**
   zeroOrOneChari_peek(\_:capture:\_: )->Bool --
   Optionally matches a character. Does not consume matched characters. Case insensitive.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   */

   @inline( __always )
   public final func zeroOrOneChari_peek
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_peek(
                  ch,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneChari_peek
         

   //-------------------------------------------------------------------------
   
   /**
   zeroOrMoreChar(\_:\_: )->Bool --
   Optionally matches zero or more characters
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChar
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreChar
   
   /**
   zeroOrMoreChar_lazy(\_:\_: )->Bool --
   Optionally matches zero or more characters. Lazy matching.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChar_lazy( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChar_lazy
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_lazy(
                  ch,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreChar_lazy
   
   /**
   zeroOrMoreChar_peek(\_:\_: )->Bool --
   Optionally matches zero or more characters. Does not consume matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChar_peek
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreChar_peek
   
   /**
   zeroOrMoreChar(\_:capture:\_: )->Bool --
   Optionally matches zero or more characters. Captures matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChar( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=Int.max.
   */

   @inline( __always )
   public final func zeroOrMoreChar
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreChar
   
   
   /**
   zeroOrMoreChar_lazy(\_:capture:\_: )->Bool --
   Optionally matches zero or more characters. Captures matched characters. Lazy matching
   
   - parameter ch: Character; The character to match.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChar_lazy( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=Int.max.
   */

   @inline( __always )
   public final func zeroOrMoreChar_lazy
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_lazy(
                  ch,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreChar_lazy
   
   
   /**
   zeroOrMoreChar_peek(\_:capture:\_: )->Bool --
   Optionally matches zero or more characters. Does not consume matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=0 and m=Int.max.
   */

   @inline( __always )
   public final func zeroOrMoreChar_peek
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreChar_peek
   

   //-------------------------------------------------------------------------
   
   /**
   zeroOrMoreChari(\_:\_: )->Bool --
   Optionally matches zero or more characters (case insensitive)
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChari( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChari
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreChari
   
   /**
   zeroOrMoreChari_lazy(\_:\_: )->Bool --
   Optionally matches zero or more characters (case insensitive). Lazy Matching
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChari_lazy( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChari_lazy
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_lazy(
                  ch,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreChari_lazy
   
   
   
   
   /**
   zeroOrMoreChari_peek(\_:\_: )->Bool --
   Optionally matches zero or more characters (case insensitive). Lazy Matching
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChari_peek( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChari_peek
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
            nTomChari_peek(
                  ch,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreChari_peek
      
   
   /**
   zeroOrMoreChari(\_:capture:\_: )->Bool --
   Optionally matches zero or more characters (case insensitive)
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChari( ch, capture:capture ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChari
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreChari
      
   
   /**
   zeroOrMoreChari_peek(\_:capture:\_: )->Bool --
   Optionally matches zero or more characters (case insensitive). Lazy Matching
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreChari_peek( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreChari_peek
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_peek(
                  ch,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreChari_peek


   //--------------------------------------------------------------------------
  
  
   /**
   oneOrMoreChar(\_:\_: )->Bool --
   Optionally matches one or more characters
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChar
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreChar
   
   
   /**
   oneOrMoreChar_lazy(\_:\_: )->Bool --
   Optionally matches one or more characters. Lazy matching.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChar_lazy( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChar_lazy
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_lazy(
                  ch,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreChar_lazy
   
   
   /**
   oneOrMoreChar_peek(\_:\_: )->Bool --
   Optionally matches one or more characters. Does not consume matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChar_peek
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreChar_peek
   
   
   /**
   oneOrMoreChar(\_:capture:\_: )->Bool --
   Optionally matches one or more characters. Captures matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChar( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChar
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreChar
   
   /**
   oneOrMoreChar_lazy(\_:capture:\_: )->Bool --
   Optionally matches one or more characters. Captures matched characters.
   Lazy matching.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChar_lazy( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChar_lazy
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_lazy(
                  ch,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreChar_lazy
   
   
   /**
   oneOrMoreChar_peek(\_:\_: )->Bool --
   Optionally matches one or more characters. Does not consume matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChar_peek
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreChar_peek
      

   
   
    /**
   oneOrMoreChari(\_:\_: )->Bool --
   Optionally matches one or more characters (case insensitive)
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChari( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChari
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreChari
    
    /**
   oneOrMoreChari_lazy(\_:\_: )->Bool --
   Optionally matches one or more characters (case insensitive). Lazy matching
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChari_lazy( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChari_lazy
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_lazy(
                  ch,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreChari_lazy
    
   /**
   oneOrMoreChar_peek(\_:capture:\_: )->Bool --
   Optionally matches one or more characters. Does not consume matched characters.
   Captures matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChar_peek( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChari_peek
   (
      _ ch           :Character,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_peek(
                  ch,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreChari_peek
   

    /**
   oneOrMoreChari(\_:capture:\_: )->Bool --
   Optionally matches one or more characters (case insensitive)
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChari( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChari
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreChari
   

    /**
   oneOrMoreChari_lazy(\_:capture:\_: )->Bool --
   Optionally matches one or more characters (case insensitive). Lazy matching.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChari_lazy( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChari_lazy
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_lazy(
                  ch,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreChari_lazy
   
    /**
   oneOrMoreChari_peek(\_:capture:\_: )->Bool --
   Optionally matches one or more characters. Does not consume matched characters.
   Captures matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreChari_peek( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreChari_peek
   (
      _ ch           :Character,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_peek(
                  ch,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreChari_peek
      


   //-------------------------------------------------------------------------
   
      
   
   /**
   nChar(\_:n:\_: )->Bool --
   Matches exactly n occurrences of a character
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of copies to match
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChar( ch, n:n  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   @inline( __always )
   public final func nChar // Match between n and m characters
   (
      _ ch           :Character,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nChar
   
   /**
   nChar_peek(\_:n:\_: )->Bool --
   Matches exactly n occurrences of a character. Does not consume matched text.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of copies to match
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChar_peek( ch, n:n  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   @inline( __always )
   public final func nChar_peek // Match between n and m characters
   (
      _ ch           :Character,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nChar_peek
   
   
   
   // Capturing version:
    
   /**
   nChar(\_:n:capture:\_: )->Bool --
   Matches exactly n occurrences of a character. Captures matched text.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of copies to match
   - parameter capture:Substring; (overloaded version) Places matched string here.
  - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChar( ch, n:n, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   @inline( __always )
   public final func nChar // Match between n and m characters
   (
      _ ch           :Character,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar(
                  ch,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nChar
   
   /**
   nChar_peek(\_:n:capture:\_: )->Bool --
   Matches exactly n occurrences of a character. Does not consume matched text.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of copies to match
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChar_peek( ch, n:n, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: Equivalent to nTomChar call with n=h and m=n
   */
   
   @inline( __always )
   public final func nChar_peek // Match between n and m characters
   (
      _ ch           :Character,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChar_peek(
                  ch,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nChar_peek
         

   
    /**
   nChari(\_:n:\_: )->Bool --
   Matches exactly n occurrences of a character. Case insensitive.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChari( ch, n:n  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=n and m=n
   */
   
   @inline( __always )
   public final func nChari
   (
      _ ch           :Character,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nChari
   
    /**
   nChari_peek(\_:n:\_: )->Bool --
   Matches exactly n occurrences of a character. Case insensitive.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChari( ch, n:n  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=n and m=n
   */
   
   @inline( __always )
   public final func nChari_peek
   (
      _ ch           :Character,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_peek(
                  ch,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nChari_peek
   

   /**
   nChari(\_:n:capture:\_: )->Bool --
   Matches exactly n occurrences of a character. Case insensitive.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of characters to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChari( ch, n:n, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=n and m=n
   */
   
   @inline( __always )
   public final func nChari // Match between n and m characters
   (
      _ ch           :Character,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari(
                  ch,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nChari
            
   
    /**
   nChari_peek(\_:n:capture:\_: )->Bool --
   Matches exactly n occurrences of a character. Case insensitive. Captures matched text.
   
   - parameter ch: Character; The character to match.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nChari( ch, n:n, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: Equivalent to nTomChari call with n=n and m=n
   */
   

   @inline( __always )
   public final func nChari_peek // Match between n and m characters
   (
      _ ch           :Character,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomChari_peek(
                  ch,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nChari_peek
            


   //------------------------------------------------------------------------
   
   /**
   upToChar(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChar
   (
      _ ch        :Character,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacter( ch )
      {
         cursor = ndx
         result = tailGate( tail )
         if !result
         {
            cursor = saveStart
         }
      }
      return result
      
   }// end upToChar
   
   
   /**
   upToChar_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character. Does not consume matched characters.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChar_peek
   (
      _ ch        :Character,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      var result     = false
      
      if findCharacter( ch ) != nil
      {
         // Leave cursor alone--peeking.
         
         result = tailGate( tail )
      }
      return result
   }// end upToChar_peek
   


   /**
   upToChar(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.

   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChar( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChar
   (
      _ ch        :Character,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacter( ch )
      {
         capture.s = haystack[ saveStart..<cursor ]
         cursor = ndx
         result = tailGate( tail )
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   }// end upToChar
   
   /**
   upToChar_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character. Does not consume matched characters.
   Captures matched text.

   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChar_peek( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChar_peek
   (
      _ ch        :Character,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacter( ch )
      {
         // Leave cursor alone--peeking.
         
         capture.s = haystack[ saveStart..<ndx ]
         result = tailGate( tail )
      }
      return result
   }// end upToChar_peek

   //-------------------------------------------------------------------------

   /**
   upToChari(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChari( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChari
   (
      _ ch     :Character,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacterCI( ch )
      {
         cursor = ndx
         result = tailGate( tail )
         if !result
         {
            cursor = saveStart
         }
      }
      return result
   } // end upToChari
   
  
   /**
   upToChari_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character. Does not consume any matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChari_peek( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChari_peek
   (
      _ ch     :Character,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      var result     = false
      
      if findCharacterCI( ch ) != nil
      {
         // Peeking, so don't advance cursor.
         
         result = tailGate( tail )
      }
      return result
   } // end upToChari_peek
   

   /**
   upToChari(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character
   
   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChari( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChari
   (
      _ ch     :Character,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacterCI( ch )
      {
         cursor = ndx
         capture.s = haystack[ saveStart..<ndx ]
         result = tailGate( tail )
         if !result
         {
            cursor = saveStart
         }
      }
      return result
   } // end upToChari
   
   /**
   upToChari_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character. Does not consume any matched characters.
   
   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChari_peek( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToChari_peek
   (
      _ ch     :Character,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacterCI( ch )
      {
         // Peeking, so don't advance cursor.
         
         capture.s = haystack[ saveStart..<ndx ]
         result = tailGate( tail )
      }
      return result
   } // end upToChari_peek
  


   //-------------------------------------------------------------------------
   
      
   /**
   thruChar(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChar( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
      
   public final func thruChar
   (
      _ ch     :Character,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacter( ch )
      {
         cursor = haystack.index( after:ndx )   // Consume char.
         result = tailGate( tail )
         if !result
         {
            cursor = saveStart
         }
      }
      return result
   } // end thruChar
   
  
   /**
   thruChar_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.
   Does not consume characters; as such, equivalent to upToChar_peek.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruChar_peek( ch  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
   
   public final func thruChar_peek
   (
      _ ch     :Character,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      var result     = false
      
      if findCharacter( ch ) != nil
      {
         // Peeking, don't update cursor:
         
         result = tailGate( tail )
      }
      return result
   } // end thruChar_peek
   
   
   
   /**
   thruChar(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.
   Captures matched text, include the parameter character.

   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChar( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
      
   public final func thruChar
   (
      _ ch     :Character,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacter( ch )
      {
         cursor = haystack.index( after: ndx )
         capture.s = haystack[ saveStart...cursor ]
         result = tailGate( tail )
         if !result
         {
            cursor = saveStart
         }
      }
      return result
   } // end thruChar
   
   
   /**
   thruChar_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.
   Does not consume characters; as such, equivalent to upToChar_peek.
   Captures matched characters.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruChar_peek( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case sensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
   
   public final func thruChar_peek
   (
      _ ch     :Character,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacter( ch )
      {
         // Peeking, so don't advance cursor.
         
         capture.s = haystack[ saveStart..<haystack.index(after:ndx) ]
         result = tailGate( tail )
      }
      return result
   } // end thruChar_peek
   
   
   //-------------------------------------------------------------------------
   
   /**
   thruChari(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.
   Case insensitive.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChari( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
      
   public final func thruChari
   (
      _ ch     :Character,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacterCI( ch )
      {
         cursor = haystack.index( after:ndx )   // Consume char.
         result = tailGate( tail )
         if !result
         {
            cursor = saveStart
         }
      }
      return result
   } // end thruChari
   
  
   /**
   thruChari_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.
   Does not consume characters; as such, equivalent to upToChar_peek.
   Case insensitive.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruChari_peek( ch  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
   
   public final func thruChari_peek
   (
      _ ch     :Character,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      var result     = false
      
      if findCharacterCI( ch ) != nil
      {
         // Peeking, don't update cursor:
         
         result = tailGate( tail )
      }
      return result
   } // end thruChari_peek
   
   
   
   /**
   thruChari(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.
   Captures matched text, include the parameter character.
   Case insensitive.

   - parameter ch: Character; The character to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToChari( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
      
   public final func thruChari
   (
      _ ch     :Character,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacterCI( ch )
      {
         cursor = ndx
         capture.s = haystack[ saveStart...ndx ]
         result = tailGate( tail )
         if !result
         {
            cursor = saveStart
         }
      }
      return result
   } // end thruChari
   
   
   /**
   thruChari_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character.
   Fails if it cannot the parameter character.
   Does not consume characters; as such, equivalent to upToChar_peek.
   Captures matched characters.
   Case insensitive.

   - parameter ch: Character; The character to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true, fails
      if ch is not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruChari_peek( ch, capture:capture  ){ additional pattern matching functions }
   - note: This is a case insensitive comparison.
   - note: This function consumes all charactes up to and including
           the matched character.
   */
   
   public final func thruChari_peek
   (
      _ ch     :Character,
      capture  :RefSubstring,
      _ tail   :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = false
      
      if let ndx = findCharacter( ch )
      {
         // Peeking, so don't advance cursor.
         
         capture.s = haystack[ saveStart..<haystack.index(after:ndx) ]
         result = tailGate( tail )
      }
      return result
   } // end thruChari_peek
   



} // extension Pattern
