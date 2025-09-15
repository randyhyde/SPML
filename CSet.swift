//
//  CSet.swift
//  SPML

import Foundation

//--------------------------------------------
//
// Unicode character set functions.
// Used to initialize a Set<Character>
// with a single character or the characters
// from a string.

public typealias CSet = CharacterSet
extension CSet
{
   /**
   CSet.init( ch ) --
   Creates a singleton Set<Character> containing ch.
   
   - parameter ch: Character
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  someSetVar = Cset( ch ).
   */

   public init( ch:Character )
   {
      self = CharacterSet( charactersIn: String(ch) )
   }
   
   /**
   CSet.init( str ) --
   Creates a  Set<Character> containing all the characters in s.
   
   - parameter str: String
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  someSetVar = Cset( s ).
   */
   
   public init( str:String )
   {
      self = CharacterSet( charactersIn: str )
   }
}


extension Pattern
{
   //-----------------------------------------
   //
   // cset functions
   // Match characters in Unicode character sets
   // oneCSet(cs) matches exactly one character from cs
   // zeroOrOneCSet(cs) matches exactly one character from cs
   // nCSet(cs,cnt) matches exactly cnt characters from cs
   // nTomCSet(cs n, m) matches minimum n characters
   //                   and maximum m characters from cs.
   // zeroOrMoreCSet( cs )  Matches zero or more chars from cs.
   // oneOrMoreCSet( cs )  Matches one or more chars from cs.


   /**
   oneCSet(\_:\_: )->Bool --
   Matches a single character from a character set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneCSet( cs  ){ additional pattern matching functions }
   */
   

   @inline(__always)
   public final func oneCSet
   (
      _ cs   : CSet,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[cursor]
      let scalars = ch.unicodeScalars

      guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
      {
         return false
      }

      incCursor()
      if tailGate(tail)
      {
         return true
      }

      cursor = start
      return false
   }



   /**
   oneCSet(\_:capture:\_: )->Bool --
   Matches a single character from a character set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneCSet( cs, capture:capture  ){ additional pattern matching functions }
   */
   
   public final func oneCSet
   (
      _ cs        : CSet,
      capture     : RefSubstring,
      _ tail      : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[start]
      let scalars = ch.unicodeScalars

      guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
      {
         return false
      }

      capture.s = haystack[start...start]
      incCursor()
      if tailGate(tail)
      {
         return true
      }

      cursor = start
      return false
   }




   /**
   oneCSet_peek(\_:\_: )->Bool --
   Peeks one character ahead to match a character from a character set,
   without consuming it during the match.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if cs matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  oneCSet_peek( cs  ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func oneCSet_peek
   (
      _ cs   : CSet,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[cursor]
      let scalars = ch.unicodeScalars

      guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
      {
         return false
      }

      return tailGate(tail)
   }

   /**
   oneCSet_peek(\_:capture:\_: )->Bool --
   Peeks one character ahead to match a character from a character set,
   without consuming it during the match.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if cs matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  oneCSet_peek( cs, capture:capture ){ additional pattern matching functions }
   */
   
   
   public final func oneCSet_peek
   (
      _ cs      : CSet,
      capture   : RefSubstring,
      _ tail    : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor
      guard cursor < endStr else
      {
         return false
      }

      let ch = haystack[start]
      let scalars = ch.unicodeScalars

      // Require exactly one Unicode scalar and membership in CSet
      guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
      {
         return false
      }
      capture.s = haystack[start...start]

      // Peek: do not advance cursor; only capture on tail success
      
      return tailGate(tail)
   }

   //-----------------------------------------------------------------------
   
   /**
   nTomCSet(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the CSet.
   
   - parameter cs: CSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomCSet( cs, n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   public final func nTomCSet
   (
      _ cs   : CSet,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Basic sanity (debug-only)
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomCSet: requires 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }

            let ch = haystack[cursor]
            let scalars = ch.unicodeScalars
            guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
            {
               return false
            }

            return true
         }

      var count = 0

      // 1) Require at least n matches
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Greedily match up to m total
      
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

         // If we can't shrink below n, stop
         
         if count <= n
         {
            break
         }

         // Backtrack one character
         
         count &-= 1
         decCursor()
      }

      ok = ok && count >= n && !failFence
      return restoreIndexes(ok, saveStart, saveEnd)
   }


   
   /**
   nTomCSet_lazy(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the CSet. Lazy evaluation
   
   - parameter cs: CSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomCSet_lazy( cs, n:n, m:m ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */
   
   public final func nTomCSet_lazy
   (
      _ cs   : CSet,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Basic sanity (debug-only)
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomCSet_lazy: require 0 ≤ n ≤ m")

      let saveStart = cursor
      let saveEnd   = endStr

         @inline(__always)
         func hit() -> Bool
         {
            guard cursor < endStr else
            {
               return false
            }

            let ch = haystack[cursor]
            let scalars = ch.unicodeScalars
            guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
            {
               return false
            }

            return true
         }

      var count = 0

      // 1) Require at least n matches (consume exactly n if possible)
      
      while count < n
      {
         guard hit() else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // 2) Lazy strategy: try the tail first; if it fails,
      //    consume one more (up to m), then try again.
      
      var ok = false
      while true
      {
         if tailGate(tail)
         {
            ok = true
            break
         }

         // If we’ve already reached m, we can’t consume more — stop.
         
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
   nTomCSet_peek(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the CSet. Does not consume matched chars.
   
   - parameter cs: CSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomCSet_peek( cs, n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */

   public final func nTomCSet_peek
   (
      _ cs   : CSet,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // m kept for symmetry with consuming version; we only verify ≥ n
      
      assert(n >= 0 && m >= 0 && n <= m, "nTomCSet_peek: requires 0 ≤ n ≤ m")

         @inline(__always)
         func hit(at i: String.Index) -> Bool
         {
            guard i < endStr else
            {
               return false
            }

            let ch = haystack[i]
            let scalars = ch.unicodeScalars
            guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
            {
               return false
            }

            return true
         }

      var i = cursor
      var count = 0

      // Ensure at least n matches are possible (no need to check beyond n)
      while count < n
      {
         guard hit(at: i) else
         {
            return false
         }
         i = haystack.index(after: i)
         count &+= 1
      }

      // Peek only; do not consume. Tail runs from current cursor.
      
      return tailGate(tail)
   }


  
   /**
   nTomCSet(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the CSet.
   
   - parameter cs: CSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomCSet_peek( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inline(__always)
   public final func nTomCSet
   (
      _ cs        : CSet,
      n           : Int,
      m           : Int,
      capture     : RefSubstring,
      _ tail      : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor

      // Tail wrapper that captures exactly the n…m CSet slice (not the tail)
      
      func tail2() -> Bool
      {
         capture.s = haystack[saveStart..<cursor]
         return tailGate( tail )
      }

      return nTomCSet(cs, n: n, m: m, tail2)
   }


  
   /**
   nTomCSet_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the CSet. Lazy matching.
   
   - parameter cs: CSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomCSet_lazy( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inline(__always)
   public final func nTomCSet_lazy
   (
      _ cs        : CSet,
      n           : Int,
      m           : Int,
      capture     : RefSubstring,
      _ tail      : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor

         // Tail wrapper that captures the lazily consumed CSet slice
         
         func tail2() -> Bool
         {
            capture.s = haystack[saveStart..<cursor]
            return tailGate( tail )
         }

      return nTomCSet_lazy(cs, n: n, m: m, tail2)
   }


   
   /**
   nTomCSet_peek(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the CSet. Does not consume matched chars.
   
   - parameter cs: CSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomCSet_peek( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   public final func nTomCSet_peek
   (
      _ cs      : CSet,
      n         : Int,
      m         : Int,
      capture   : RefSubstring,
      _ tail    : PatClosure = { true }
   ) -> Bool
   {
      // m kept for symmetry; for capture we greedily extend up to m (without consuming)
      assert(n >= 0 && m >= 0 && n <= m, "nTomCSet_peek (capture): requires 0 ≤ n ≤ m")

      @inline(__always)
      func hit(at i: String.Index) -> Bool
      {
         guard i < endStr else
         {
            return false
         }

         let ch = haystack[i]
         let scalars = ch.unicodeScalars
         guard scalars.count == 1, let s = scalars.first, cs.contains(s) else
         {
            return false
         }

         return true
      }

      let start = cursor
      var i = start
      var count = 0

      // Ensure at least n matches are possible
      while count < n
      {
         guard hit(at: i) else
         {
            return false
         }
         i = haystack.index(after: i)
         count &+= 1
      }

      // For the capturing peek, eagerly extend up to m
      while count < m, hit(at: i)
      {
         i = haystack.index(after: i)
         count &+= 1
      }

      // Capture the longest would-be match (could be empty if n == 0)
      if count == 0
      {
         capture.s = haystack[start..<start]
      }
      else
      {
         let last = haystack.index(before: i)
         capture.s = haystack[start...last]
      }

      // Peek only; do not consume. Tail runs from current cursor.
      return tailGate(tail)
   }


   //--------------------------------------------------------------------------
   
   /**
   zeroOrOneCSet(\_:\_: )->Bool --
   Optionally matches a character from a character set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneCSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneCSet
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneCSet
   
   
   
   /**
   zeroOrOneCSet_lazy(\_:\_: )->Bool --
   Optionally matches a character from a character set. Lazy matching.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneCSet_lazy( cs ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneCSet_lazy
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_lazy(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneCSet_lazy
   
   
   /**
   zeroOrOneCSet_peek(\_:\_: )->Bool --
   Optionally matches a character from a character set. Does not consume matched chars.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneCSet_peek( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneCSet_peek
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneCSet_peek
   
   /**
   zeroOrOneCSet(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set. Captures matched characters.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneCSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneCSet
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneCSet
   
   /**
   zeroOrOneCSet_lazy(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneCSet_lazy( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneCSet_lazy
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_lazy(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneCSet_lazy

  
   /**
   zeroOrOneCSet_peek(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set. Does not consume matched chars.
   Captures matched characters.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneCSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneCSet_peek
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneCSet_peek



   //--------------------------------------------------------------------------
   
      
   /**
   zeroOrMoreCSet(\_:\_: )->Bool --
   Optionally matches zero or more characters from a character set.
   
   - parameter cs: CSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreCSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreCSet
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreCSet
   
   
   /**
   zeroOrMoreCSet_lazy(\_:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Lazy matching.
   
   - parameter cs: CSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreCSet_lazy( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreCSet_lazy
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_lazy(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreCSet_lazy
   
   
   /**
   zeroOrMoreCSet_peek(\_:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Does not consume matched chars.
   
   - parameter cs: CSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreCSet_peek( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreCSet_peek
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreCSet_peek
   
   /**
   zeroOrMoreCSet(\_capture::\_: )->Bool --
   Optionally matches zero or more characters from a character set. Captures matched text.
   
   - parameter cs: CSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreCSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreCSet
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreCSet
   
      
   /**
   zeroOrMoreCSet_lazy(\_capture::\_: )->Bool --
   Optionally matches zero or more characters from a character set. Captures matched text.
   Lazy matching.
   
   - parameter cs: CSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreCSet_lazy( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreCSet_lazy
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_lazy(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreCSet_lazy
   
   
   
   /**
   zeroOrMoreCSet_peek(\_:capture:\_: )->Bool --
   Optionally matches zero or more characters from a character set. Does not consume matched chars.
   
   - parameter cs: CSet; The character setto match against.
   - parameter capture: Substring; Receives matched text.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreCSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=0 and m=Int.max.
   */
    
   @inline( __always )
   public final func zeroOrMoreCSet_peek
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreCSet_peek


   //------------------------------------------------------------------------
   
   /**
   oneOrMoreCSet(\_:\_: )->Bool --
   Optionally matches one or more characters from a character set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreCSet( cs ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreCSet
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreACSet
   
   /**
   oneOrMoreCSet_lazy(\_:\_: )->Bool --
   Optionally matches one or more characters from a character set. Lazy matching.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreCSet_lazy( cs ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreCSet_lazy
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_lazy(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreACSet_lazy
   
   /**
   oneOrMoreCSet_peek(\_:\_: )->Bool --
   Optionally matches one or more characters from a character set. Does not consume matched chars.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreCSet_peek( cs ){ additional pattern matching functions }
   - note: Equivalent to nTomCSet_peek call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreCSet_peek
   (
      _ cs           :CSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreCSet_peek
   

   /**
   oneOrMoreCSet(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from a character set. Captures matched text.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreCSet( cs, capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreCSet
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreACSet
         
   /**
   oneOrMoreCSet_lazy(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from a character set. Captures matched text.
   Lazy matching.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreCSet_lazy( cs, capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreCSet_lazy
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_lazy(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreACSet_lazy
         
   
   /**
   oneOrMoreCSet_peek(\_:capture\_: )->Bool --
   Optionally matches one or more characters from a character set. Does not consume matched chars.
   Captures matched text.
   
   - parameter cs: CSet; The character set to match against.
  - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreCSet_peek( cs ){ additional pattern matching functions }
   - note: Equivalent to nTomCSet_peek call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreCSet_peek
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreCSet_peek
         

   //--------------------------------------------------------------------------
   
   /**
   nCSet(\_:n:\_: )->Bool --
   Optionally matches n characters from a character set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nCSet( cs, n:n  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=n.
   */

   public final func nCSet
   (
      _ cs           :CSet,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nCSet
         

   /**
   nCSet_peek(\_:n:\_: )->Bool --
   Optionally matches n characters from a character set. Does not consume matched text.
   
   - parameter cs: CSet; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nCSet_peek( cs, n:n  ){ additional pattern matching functions }
   - note: Equivalent to nTomCSet_peek call with n=1 and m=n.
   */

   public final func nCSet_peek
   (
      _ cs           :CSet,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nCSet_peek
         
   /**
   nCSet(\_:n:capture:\_: )->Bool --
   Optionally matches n characters from a character set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched text here.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nCSet( cs, n:n, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=n.
   */

   public final func nCSet
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet(
                  cs,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nCSet
   
         
   /**
   nCSet_peek(\_:n:capture:\_: )->Bool --
   Optionally matches n characters from a character set. Does not consume matched text.
   Captures matched text.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched text here.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nCSet_peek( cs, n:n, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomCset call with n=1 and m=n.
   */

   public final func nCSet_peek
   (
      _ cs           :CSet,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomCSet_peek(
                  cs,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nCSet_peek



   //-------------------------------------------------------------------------
   
     
   /**
   upToCSet(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet( cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToCSet
   (
      _ cs:CSet,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      

      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if loop matched.
      if cursor < endStr   // True if we matched.
      {
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToCSet
   
   /**
   upToCSet_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set.
   Does not consume matched text.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet_peek( cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToCSet_peek
   (
      _ cs:CSet,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      

      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if loop matched.
      if cursor < endStr   // True if we matched.
      {
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToCSet_peek
       
   /**
   upToCSet(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set.
   Captures matched text.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToCSet
   (
      _ cs:CSet,
      capture     :RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      

      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if loop matched.
      if cursor < endStr   // True if we matched.
      {
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToCSet
       
  
   /**
   upToCSet_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set.
   Fails if it cannot a character in the set.
   Does not consume matched text.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToCSet_peek
   (
      _ cs:CSet,
      capture     :RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      

      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // True if loop matched.
      if cursor < endStr   // True if we matched.
      {
         capture.s = haystack[ saveStart..<cursor ]
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToCSet_peek


   //-------------------------------------------------------------------------
   
   /**
   thruCSet(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func thruCSet
   (
      _ cs:CSet,
       _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruCSet
  
   
   /**
   thruCSet_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruCSet_peek( cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func thruCSet_peek
   (
      _ cs:CSet,
       _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         // Peeking, set reset cursor position.
         
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruCSet_peek
  
   /**
   thruCSet(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   
   - parameter cs: CSet; The character set to match against.
   - parameter capture: Substring; Receives matched text.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   public final func thruCSet
   (
      _ cs:CSet,
      capture     :RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruCSet
  

   
   /**
   thruCSet_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Does not consume any characters.
   Fails if it cannot a character in the set.
   Captures matched text.
   
   - parameter cs: CSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruCSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func thruCSet_peek
   (
      _ cs:CSet,
      capture     :RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor].unicodeScalars.first!)
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         capture.s = haystack[ saveStart..<cursor ]
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruCSet_peek
  

   
} // extension Pattern
