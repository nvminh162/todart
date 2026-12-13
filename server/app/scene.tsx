import { Check } from "lucide-react";

export function Brand() {
  return <div className="brand"><span><Check size={23} strokeWidth={3.4} /></span>Todart</div>;
}

// Phong cảnh SVG co giãn theo khung banner. Các lớp đồi và cây dùng chung ở trang đăng nhập.
export function Scene() {
  return <svg className="scene" viewBox="0 0 660 230" fill="none" aria-hidden="true">
    <defs>
      <linearGradient id="far" x2="1" y2="0">
        <stop stopColor="#ccc7ff" stopOpacity="0"/><stop offset=".48" stopColor="#c6bdfd"/><stop offset="1" stopColor="#b6affb"/>
      </linearGradient>
      <linearGradient id="hill" x2="1" y2="0">
        <stop stopColor="#b8a9fe" stopOpacity="0"/><stop offset=".45" stopColor="#a194ef"/><stop offset="1" stopColor="#7972df"/>
      </linearGradient>
      <linearGradient id="front" x2="1" y2="0">
        <stop stopColor="#8d82ed" stopOpacity="0"/><stop offset="1" stopColor="#504bb6"/>
      </linearGradient>
      <linearGradient id="balloon" x2="1" y2=".3">
        <stop stopColor="#ffb487"/><stop offset="1" stopColor="#f17366"/>
      </linearGradient>
      <g id="pine"><path d="M0 0v-66" stroke="#5145a1" strokeWidth="3"/>
        <path d="M0 -100Q-13 -40 -9 -21Q0 -9 9 -21Q13 -40 0 -100" fill="currentColor"/>
        <path d="M0 -100V-16Q13 -10 10 -45Z" fill="#332b92" opacity=".23"/></g>
      <g id="house">
        <path fill="#fff4df" d="M0 -33H61V0H0Z"/><path fill="#f3c8aa" d="M40 -34L53 -50L66 -33V0H40Z"/>
        <path fill="#ed7658" d="M-5 -33L9 -52H54L40 -33Z"/><path d="M40 -33L54 -51L68 -33" stroke="#be534d" strokeWidth="3"/>
        <path fill="#6355a4" d="M8 -23H14V-15H8ZM25 -23H31V-15H25ZM50 -28H56V-20H50ZM50 0V-10H57V0ZM8 -9H14V-1H8ZM25 -9H31V-1H25Z"/>
      </g>
    </defs>
    <circle cx="482" cy="103" r="62" fill="#fff4d7" opacity=".48"/>
    <circle cx="482" cy="103" r="49" fill="#ffda9f"/>
    <g fill="#fff" opacity=".85">
      <path d="M142 103Q150 91 163 93Q186 58 211 90Q229 84 237 98Q255 96 266 103Z"/>
      <path d="M538 59Q542 53 554 52Q566 35 581 47Q606 19 625 53Q638 51 645 59Z"/>
      <path d="M376 110Q388 102 401 104Q416 82 433 105Q443 102 452 110Z"/>
    </g>
    <g stroke="#7665ab" strokeWidth="2.2" strokeLinecap="round">
      <path d="M380 64q7 0 10 6q2 -6 10 -6M412 42q5 0 7 5q2 -5 8 -6M422 80q4 0 6 4q2 -4 6 -4"/>
    </g>
    <path fill="url(#far)" d="M0 201Q73 184 143 174T259 144Q312 123 386 150Q474 138 561 99Q629 69 660 97V230H0Z"/>
    <path fill="url(#hill)" d="M70 230Q225 120 361 164Q526 210 660 115V230Z"/>
    <path fill="#9c8cec" d="M389 181Q507 132 660 143V230H449Z"/>
    <use href="#pine" transform="translate(520 157) scale(.49)" color="#7966c9"/>
    <use href="#pine" transform="translate(533 157) scale(.72)" color="#5856b7"/>
    <use href="#house" transform="translate(458 163) scale(.81)"/>
    <use href="#house" transform="translate(557 152) scale(.6)"/>
    <use href="#house" transform="translate(504 166) scale(.57)"/>
    <path fill="#7b71d7" d="M300 230Q445 133 660 153V230Z"/>
    <path fill="#f6c6af" d="M503 158Q459 166 487 173Q555 191 480 230H418Q569 191 479 177Q438 168 503 158"/>
    <path fill="url(#front)" d="M134 230Q280 153 398 189Q525 227 660 170V230Z"/>
    <use href="#pine" transform="translate(593 194) scale(.85)" color="#5950af"/>
    <use href="#pine" transform="translate(615 203) scale(1.25)" color="#443e9a"/>
    <use href="#pine" transform="translate(637 201) scale(.94)" color="#5e57bd"/>
    <use href="#pine" transform="translate(348 202) scale(.41)" color="#6356b7"/>
    <use href="#pine" transform="translate(365 206) scale(.57)" color="#5752ae"/>
    <path fill="#484198" d="M445 230Q534 214 584 194Q617 181 660 183V230Z"/>
    <g transform="translate(303 22)">
      <path stroke="#76548b" strokeWidth="1.6" d="M-11 65L-6 80H6L11 65"/>
      <path fill="#995d59" d="M-7 78H7L5 89H-5Z"/>
      <path fill="url(#balloon)" d="M-9 71C-18 59 -37 47 -37 30C-37 -14 37 -14 37 30C37 47 18 59 9 71Z"/>
      <path fill="#fff1d9" d="M0 -3C-29 -3 -33 33 -6 71H6C33 33 29 -3 0 -3Z"/>
      <path fill="#ff8a67" d="M0 -3C-11 -3 -12 30 -2 71H2C12 30 11 -3 0 -3Z"/>
      <path fill="#d15758" d="M-11 68H11L9 73H-9Z"/>
    </g>
  </svg>;
}
