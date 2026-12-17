-- oink.industries
-- lua source: addons/sunseteasy_boutique_ingame/lua/autorun/client/cl_sunset_boutique_v2_html3.lua
-- Boutique en jeu : morceau 3/5 de la page (généré par faire-addon.js, ne pas modifier à la main)
SunsetBoutiqueV2HTML = SunsetBoutiqueV2HTML or {}
SunsetBoutiqueV2HTML[3] = [==[V5o3a+75bTrcngQUPuIgoi7AoKOP9VjfVX9ndU2OCXAvfUm/kjbi84dw79I+sxyAILbj2N4m3KvI7rjHhaUA6arP7TEo5D9iOkGCsuoqTaTh8KBwVWrUnNuSOJT/6x5JEIlXqd86sb6CGKooyH4XQiOiuUbXdsaNhh34V/slhBDYBc3lDyIaREOZyen3BgMcfzLQN6evIiWaRx/o9HjxR80Sn0mqaCEe3XjnhrHVjlkdnnTiea6s4V0uaI0UvxlHTgi6/u7U6Pj6/sLk+u7S+QSivXTwMJQfJ0VCTYfVE58eZdvdvFfHGMQ7vvV261seMRuLrlHd98vjCbME5roCiiTsGxYPbWAnBySk8V67iwW2CtMNJl/JiY45VJf3UoCcL5eaqWn7NIk7e4O4rsxkkU3uTypVcRHubLG+h1QaeF1NPyoZAV3td5VCTewJv3srV6Hyj1oCbrGgEOGcvRopqLlCZATw/rfL8XLgkhe3NV1RB7gjcNdmUd6x8nvCiZ6eMbCyIqlGZAor0o5pvN56LypGhvn6mfKQvZ3CNWrBnKrJwaxVo0foo+G39lqLSwZfyI2jHXo+f/73M231ODitaIYElprW08SAtVaorgkEpHvGA1l1yDsX8ps5PlrK+t6s3pCFQJAqva3RJwcIGNIEriklt9agzopbxkRMzh4aNxL2EHhj0ReQ4HjBZPlkuQbulNgwvNDtNhs9glanNk6eI40i0btW6vC/9ceN+o3Fd7bl3NfKK5Xohs7tGxSdpVadNh/ZYMUK291G9Pur4UVXSBqDCgbEufnup1/R/Dq+2MnrIC51SL8+KjBDQlSwEpuKjzw05q6/N+UtL2xum3GW9UUSIJE4jVVHjcb+e1ur1b/5gbTq1KZjP6ZRHlIXNnAmNRLzpcKi+i83jxFL/3tHR0dHhzjJifIbE7x5dNDEq+NEdYxb+3XdDIxFv+ujw8GepedESya6z2jPgbMDOnZdA9lzangFnM3eutkGnJh9NhU8JMBvCfZbFwUQSE0q11WnDHPRxia73qBq4gEg60ZcdV0Asiuav7fb8vX2kQDUUbzE60PfG69CuZhR1mnW99w6lSqRP+sfaKyDsFenIf/kiKe/M6g8q6fCU1f7fs6obfUMWoBe5Gfua/zEOe03sFHTn0cN1TPkybgnTLxTcV+POeKzfAMo+T0L8eEb9DCOwPCD6Kpij2BLZv3pAQmHYNL4afhbbL5f4xQy0mj8qpX92dqjgKqK166aMjFF9x4XZ0PXXl+qI4EbGimNJiORr5LQOc2jH8bM8gIXtUyfEjO5a0SJqksrOdUxvyxQoSCyLCDUVjUNB9JzzqmYpPByk02yG6aHI2ZsHUsCn98NOoN9+t1Rra5JCS/HatCnk2Gm983yYvmRTb1XTANy8xSuHEqr54JwlWAeq0sExQ6EciBkJcphW6Bvznf1bo1yLO7BJpzdpRbS7htUwp9ROp5N+LSg3ZmesFh2TtksPIubbBocNTf2G75OwMm+z3LsYCqttau3spk21kVBx/h1JkEKsSJHQshqllVpXtUUXE9+LyqxgPHdU8piVjMFHxM+drvPdx264SVOKaDgzHVWhc6pzuAm8+wYQKA+m2zsmCcAjRAT1fVCpoMuX9bIsjoWCIXc67m8lbHOH1l0dRRAw+vm7LmEB3MAxcH7jZmCZCZDRamjGAJtmkZv/mUacjpT6p1odsSum4s7Ycb2oukPe+btdrJz3TnbEoRd9fynRCT0Y2k7sh7o7gIuaCkopEN25LCdc+E2SswoihIs0dD05om/HiDPM8bizbrG6g6NciEENOlhLqN6sinXSP5ciFivhNgSCIY9OQAWuYAlKzicPVockin8YNSPaYyAobqTkxmMAry/jOeJyEGg61tvTP72ZssnWJhwwAQ3htcxwzq9YNNU/qyLqigvbvPaFtzWTMUPAWWnu3782o6PkVVhH+CQaSnpm7B4hqFLUFA9OoICR6O/hUNywW87Q4Vrnln5ZP3jpmJM4M5iK5LZDLsRaDloPppudhLB3WJwdCdA2Kx0mjFmI5M/2Z5Wapp4+TR0475eBt3Phz5EWUPZ/ZSBGGB1vp/x/B5At16UAvCmYAGJdsaZd27BlYmtsgIgDz+jUVCA/kz+TCtF8q/5u3cNSDDUyBg3mD2d7+e1kMXvOcGnNZM+K7/3Mxx1lvC3785gI4H7wLbTe+7UwLGd3qN08uszdaOZtBucb5jMVKCD5TmdzxcAMb/tU9LoTWbuTK+TECwvGv7Sa82HFq0U8mIpMNRx3XSB/HmOL5L0a7Y+bfmkdl2zOeFKsr2Xs+a1Y953vzKy3c/UivL/UWWkjOdU2yu8+7gutse1ExH/hONfRea+x2ktDrL1bfyT/0moE/th75pvv/Yof3U569cI3OU/Ug511Zg3747gh2caFhZRi49+KryxulqWaPP4/j2UJ1MJtVMuTPOic8ZJKW3JChTDU220t8NlcJJIbzj1WCUCnDiFZdcDdQpjEXi66HO02IXb0zMsHKZ8nWOe/YZ7GiXW/aAS18WXwfEl/4DxtbACp/LOY2U5zo3LBJfvTZsXdbgZkDW/FfBZ+B5Dw98PoOqI+/eRW8sOfWPz6o9iDn/M9kil4dUeDfsVfBEpO+vlreJ/8ZFFT5J1mD+GGYj6vqsoec84qk08kIE9sqTq1sPTxG34v/rCIvoTWIzoHqzG2XKbX8ev2S3Wgij0jvOfTqzqjLemfhbkAZ07yBFs1Tuw/5BqsdoTTa5+N/nfXYP7CBYCz8+WgBjWKZ6EszNFv+7bzUaOEPt5UTIUejQAic5JXIXk+T6+f7k5/PWLG5Cp5OnjXSGVQn2rO4a7stG9/e746BO3bd7Ybk6b1T/3/ysnpK+j+Ozf31tsWvkF9sXCr0Ufot/yM+aCFBZbDOqW2nA4nzTjpbjrNTHUlhxXRecWEUxZI5OcGOmQmYgDd886XKlVjdcv5AwG/xxXGbgagEkfC7srHnNqkd4TQtZxiX/ckZVCmR/zvyg338An5Tdhj5w0DRyBWNU3VFAxmrjCAAwQ9Vns7x2MAwQM7KDpPbmKIDqKAl7vdhvUokAco5fZafk/LXlQrzt377PmsTidZOx1uZW1tcWYyxHAbXBFX5ueLDXocD5cmt9HT4lv/re+KBUbZu1dK2MTpL5oW3AOlG2pBfiahNkMYNsqGXi5hbiZQfAvfjIP7okgrB4CdEBql37cdiEHsRZc3hAidp+YjMq9xeCPB4UbMj+7Pbw5XDYabE2s3NQxPidwpsWXSo7xCp8SdYzmGOgd/li8HbXlkIjcM2aYqSvGUURVJd2yvj5Qm9nI7KDZAyhbw3eearb35sZJuRZQsUuVOh4t3EqD6lF+u79oWaIYdKDKGUXkiSLEUP7lSJxJLbFnd1sV0j8O5Yr4jI3dGs5g0k2oMmmGNHIXuUG2GMLR2QihJk3FBzqEVyzxtTt9PDdbrUUi9iZpyJENNmgwpE4hYd+kiSFkvF2g0b7BSIoq2o1xBM44gdeH3jZph+L0Gccw8S1vHxGCWvZjZYr7FnbrmnPVO9Qg0LNKaphAuxFLko1TmydODLUhh0cVtv0KPzhtJLAgk0S5oyriQUwthuDs0Hi8WYqbJgDKfOK/tPV8t57jkCUV2aiRZdrkclMnMcJnBkXhDMTmNhArgHc0rAQhhKEcANT+uk8ijR0Kw88w4Rp8EcqKlhaNtpgi1/JB2tfa9fiEgmWt59p5ojR0p8rzI3x6oMdYRpVUGaEAGMjmmzO1mQYtkxkgdDtupAFmTxa1MgUbJI4wBIch9z9TK93cwKl1rml1K90kmxxCHTMfQtbV0E1r793J1pvBKK2KCACEUdX+7py7cgB0x99b+B0APPlmcDwVDBPj/+R4QC4spLklepIQ9CO91jR6fzbM6bnsLPTa9cXd9KqW9E2HIXvvBeBKWtNSjHUNIfajPfR3CcA7+7OC09WhbNxIdEMOZ1kYpQ2YJVBONKSAWZ7Rh/KpDbX+8q8Phq4a6Zu9hwg0bNUpo7kcIYZgaRPIvi5PwO+v/lPrJmKdCDnP0oCernJCzGPh8Xtz0E+GU1NCcl1aftcR89cyF8fK/KPc84WZwxmxZmTXGsUUUZ7R4Gbd0urvLMKt950sh9ZArOkr4a9jS6JPOU7Qy2SQpT6U8kNPvh2aK/WZkzjZt1McqyfeDnennEnMD2SveP7JwDHlPdrFfhgvGmumtv6NBS4ECxmClWr1XA/gDPbWqsPJlZBAmNeZI5wqzqyL7asqpJzJBHTP0tM8JlcOJiqrKkpKU5ho00cRnchgH7Q16xDZ9QOt2ba08cwBWTX8onhYDKmr0YMwXAqGoeDjiAV6bJqG0T5L+tFNZisNP0IvtlpP9JZdOLh9+gqKeOc2PyvQOQbhbeO8rRgyXNjudenokYwWjvBococU956IVbSnMJdIf0lg37qqflbPJiH1j9vkWOsTkZR80bSgnk5Y+XOe0gxohLlXAXFWAC3ySdEc8LPJMbmyI+LdXZq4dcntNImD0uo0sr1t+WZSFuu3/j8GB0Hunj4SY3MbfpGwu4PEv45ZvvuQlMecyz9p7P6RaWTUo2bfe6PKHE/LYekSg0XfZbBBV30eZxauL976jwTxXvrv1Q7NP/nSpl1r54cD/c7TF92z8Kx+Gc90pWuiAIbXoetoLT9FiKZCZzR89Th3c7iqaCIIrwAJyvWXqrNxv6jg2j1TCWR4pYHO2KWB3xCAOuhthQhUNJlQINzaS8986cILHTu9Dyy5pRGijNQeAO7t20R2Mj6QtV9gjHoqw1Bk/6dZ6KYH2O2Bg6zfNcfmS+cMGgyZg+fE7w97usFsczelu9Z66UKdP/L1C7oH3x9RhcQ/g6329PX1LQay4RRYFTGoJ+mA4KynwYAhxU6roOviAhWIAWmycDmNo9xqeJgs8RyPIx0cc7kFc6WcrdJbOWAAVJ1gktTQkVVkReYjBW47H47rB+miiJrGb+VIJphIqKhVSSsdZT0/5JWFYd0Oi8rwVlvkbKAOJjWf3Ymhuj1sk9UrEWcyKu8DmTJetdW9nXV9xxvEKoymmU8Yf9BrUcPfClKh/Bg/futf416Faua/CUmVK6d69FuPQt/e/yDY7YZw+Z9ARgwCUWD6cyaKxv791oMkytb9hNubJd9tqhkFT91vfTl4NzThwmMsc30TSKwBLrZ3hAfof5AR/IvOSnTPjucvqPzWKMpBX3bMNM2q/XixpuoADt25L+2WXD+M6pg1DnUMynAZ2emzbNB0uaBCPsnjSXbzVc6QGg5WrQNqTpwHfPhr2oAIdGD06G0CDKN+82l0SL1c+FuShokwYsOAU4DtGAZmFGmUYjMwnCfxAHxRCB8LMLrUlEg5HEChKU72kEMwiyEa1Wst7BoZubpaaod7fMAnw/yeZ1Ap1/qG1KBvwCsPaxgy9n2RMOM1QqC+zOClaNF6VqPubVTt+Z1fMfvHcgHIcrqRbNGY0//HpsfEpd3N1FVtObmQ5l2iLgYbJ4YxWdNPi3KzXaJFnEN65SYw5wkdMPMjEDCAOLydKsY3ahgZOaby/j0gO523iHIgKWEoFwHOJCRfm8gDf0sylmaic+BJakYS1HXvAkzufZWqQCFQLljmGc7zXVOwq7zKHnQcucbnxDzvOk7szgVLru8WD0dSbTO51tQQ9vxnt+k+KZo+WE1Tg9arKp07ccP7VNiXhLz5DZRuD17Pjp+VgAlN2TJOh9XYcqTQGqkoh1XmKcyB0ZAc3z2WWbAEJkP5EwRYRfHMFJlg5ooPsUq5Lh+ONDBLfYIkIcu4/nOVOIa624eApmQUNQgtw/OFB95M5HZvJHV73hbGB+si+MO6/CeI1zBCSI0l56++glGaGCEl0hyh61iCgpiVjwauXf3O8mmKggMbbcfvAOvRJ+Kcu+5cTwsIfHPi73dvDM46V2mHd/ibRjFk6pO8UL56uEXuFNyg3OkMXMwW3VtBayZVdLvjAJ2mEsglj5Hc4omSBRzG88zKc86JHZHA8Ox4vn1YiAM+T22bYGhLKzuLmXDeliGYRkOKUD2VBpX+8fhmP7ralF5PPntZEueziN2TQAWVC4WZDCylE4b8O/bpWEhk8Tz49vpDoxkET7IHOn9z0zmM8Hxv0fRhPgpjJzyKGPuhXSU9qEKHleS1r32FkEaXInikUvqFHATfVDCiDlwcZDGSExsJcRZdMT2iyINEEXXGr6BZJNT10FZHmPH5+tAyQrTIgRcGIhgoFYhgDwP0dtrI5uQyhlUjekX2+KZR8pgvFo5sqJ6Nv8AUH5CGF+yfLMBWtzMsqCzM9Re1JCmR12htedKl0G9ONKnJp4XB04Rd71T7mmonB3IdJWkVUJxShqIc5ALgyY/rNeHrz2IBXrqKgCs0iACIjJXTSJpeF+5IeT7bh9EoMGcUm7g1fIWvhOYrjGz3wAikXf7R4UlYwYd/000cGWHBx+TLNGpJC/ZgQyuOjhG8fjb+88jRi4PxSgxdISf/Xzho5O3wX5YCvn417nV+9661vrblk6NAEzY35B3meOcBKnYj9GGIdyUxa5MskdEO7u0213EUXAlWnsUq8dEi9r+4cn8Jqqh2FSlCqnGlHxkzYcEKsM4j+giogKZnCqYSbbugdINjAtzp3eNE6Oys57gvXkihobwcSMODr2LVO11BERacxcwJrorY4ueP0eh0iOYQ1lqKyCoxO/kc4wSYOrtCySya2wYah1ATUQZ3k5AtfZaHCFKSy0uW0TM0CeD9wNZ5jGGmgnUwjRBxkCZNKw8SRX/YrbQL8MRAw+TSSZRbCGOXEw6sWhQIJGSDaGpeqWyMqSRdt0DKkCIq20T0X3mY3iaPAZTqFL4YUdNSJp2SgqINjv+zPejY4OBzfM8p/93Kj4VMEk4Z58T1TA7jbyWVyx+JswAc+ksdCiZc+RNauyQp21BcbMvirNStDpZTjgCLC6nEBhSozHWxD0hTP4RPW/Lg6clsWBbc3k6Il/VFMfVcvbpw7pNUczfD9ozsSSn4jUSG0QIscC8i9Yo7jBGu9QCLKpGz7uTCKVoMh/O0Taxs0fpoi2UReBTGyTbPJsgtphOdBRt2rFluituUFZy2qiUs7SlWaYaooqg92WYqmdxnmAogOivp+6GQoxGkHVBaQAnxVqULauHA9w0StIxQU4hlk2WWHloSAqnj/vbOQSHahBsKZaeZd4oEvhGOna2aAodQ/qCQqw1yBWOUPHvEzNKvajhsW1FCiGczbjTgY+oVw4l5vMHICCMeSEYUveapqpc7HCiFP6f/mynY3SAJcvkJ53s6z1K9m5JwXEJKvpMOb8POzy1acZpnsdw2LkXn7/z2qtdJAIWeKqMckk46a7XUffBo6mRBOqU6CHJZpkTIQb/WVBfuQGV3Wk34aoPKFts+WiDyz60gzZaAURYO6Pu1Wb1Vk4TJLlD89aSXjWvJdslh0Jw1AzxFOYtI43grfSfABd284A6gTcomKWp4b7PI15bWBe6q7w/nngHR/TIJrIbWTIclQ8qk1/CcogyLQSA5HcZtiTufDdEDBJyHVOJIYHV4daRI6yhbFQaa7cQZuRB6LuxNNMaAVTyfGEtoTtt3pRcdSDkaC6tTxaG4o4fX+4/CiQCH/SjqYZI5zQhKSZ/GsGu9UHhQXyzRkDa3WwNgKVcq53tdhrgtuJHz14Npjl+sAPRYnz7xN9nmiup8KkAA+RSxPJdluxXHdf33OK8W2nuZo8V8lGXLunMypJV/EGx7uVOsthwd/YJ4lcIAD2vZBo4RKiPZBp5CJ2PahSDkTUO6MoqrCCxCw1ZQg+zS8phy44QW8ioGL3cTkw870T0GLSfP/iSwzEzq0qpDHtBeKBtPvSU97dPiFYGpSv4Rg3WnfQm6k97TpALvaqusONwHDXV0bUWD1f9fR78z19/z5YTa6et5UANOizKk9OlTyhnMK1BKJsTI/CQv33d1oXcONfwuV6/+XUJTu/ApiBSYId9VtRQGetwmMKPOXpnUna1lVnyRjMyPNDpgjC5VCDyzJSDR35/O5P+Hpah4Q6t7ExBBsCrKMz4d1WC1NGy0aKFBMS0oybZ0ARfPOC+nkjE4UavTKUcJli9vIFWXUkUidkj4No1Ro5GG931aw7L1hFsM5V0AezjX/eN3arlCIReOeTTNfrl6owY6NgfrmxjqHgBxLz7SevuhHFgIx8/w3dQ/rQRWA9PfnxNYJNZpFq7N4ybs008drccvhhm1tWTXzQJs8t7MpqpfJF+uSLFx4hYVB4FmWnRFqDjOD2nhLydHwyCkjTWeLUmMbARoyKRmSgCJoAGsTdJFFH031htw3LzmzSo10I4cRuKFFcV1xmu9+ziOmoghx/rAy52mniskST2E44wl7UCNrF2NDCShq1TdKhCdAc9CoKzk4jZ09lmon60/L8gBV2jqq0JLEH4LZNbnW5BxSAtewdpDeM3qWP3gD8X6wNWIs3kcRsfMrEe1tVeTb4wLChnXNbCHkwB/1H82frAUXvSYK2L/vU0MfIj0J3egyTSDqSZaYfTO+E7qSYkCgW7VkJUalJrMfjU2VkVhY2HojdBlC2jLUjSi+EzlWj8FqsWHUuMXHfhVbF/g4HtCRwCwkBsuJsSluHeBk/+TzOzrcViissbRfJ2LD151rqMmpZVTvEnxFFpFftTrG5SrnU2gBXu5YVZ9iDFrZdpVA5WXoNtiUr+w9XPbokMSTg9tWI8H74tPCgwna04e3Pj/DicDjB/fWtvXn4BE1I92Haz/+GpEaDsJBTItBknkbtsLgIiObSt36RONI2pi4YOJFYHCW7j7MiVaCiCAi/1TdCGTKl4ou7Mp2AD5zmS01TZLakRXuOoXN+48wL2UzaKr8dVvmNxjLCfuEybwaBRmlb+TE2Vtba5XcPpGjdMjOm8auLDAQrp58TLrbELRT4bexlfO0cAGF++aODZs9ve505ULSdeITTP62N9Rpo7mN+oaXyyiY9E9dvr+BmV2Fd0r/PWEBcvEoSSf57z2kbHtPfu/eb5ytgyF1ML7bekUbnXnvTqs549Vc9BsCJsZYiIn/c5RxgU/L1P1/nzrX+NZaJd84kTNxaZ9P429fWXAocufJxyTzGsnbmY22sZXzFfGFqjiV8rVJVUUV0dQNq95rAXIUFZ/EMtb3uEUaRas+yoPNTrfIakZ0GuptH4E3+RnEP5macOz7CkppU/YGT3qYo1Kh2jMHIw6PVcERWXnfgwBDu+M1j296mDNNaN7dOXIwMtMbUg+zU/c4i3k+PGl3SMuQ1tapFx11ddOzrmSVSMIL+t6mPEl5GqulR5mc6aRy62RbHBhMFzjDGPBC/NsunTcHCWdUv9y5gVcIrFQmBLKqSzag1JJP5JQwakUtLZ3MCFO1HdasHM37pOAIALrbkpWB0bc2FMXF6VQNX/OehsT5C3614gRASWeJSBFoVmavZ7hO5cIxjp1jbITASD2Z++IcuwjreL9x+84dxpJN0idCqhAKwfQ/Fn5CKLptirDgVVQ0o6IYm+K28nss+C+sO5gOB0+wfSvF5MDq4kjMLh8DncyT2TmjDWVb2skpZu0OkYQPbkr2A2ejeeLIcX/+SBXOZMQiY3CcMQL4TR6plaK+tDgLbAiwUL8CzVb7uLH92CvqAF2Ia7qQoyCXry5KtrvySasrAt1orfHhODUrTmc8+PSpOGpF4xnZnfWrjXO+SMYPKxqT7Xnhum5BRAzUjNFHfUaWie8QKuimGeDlqkUGz1TkLjhFIJ3jyXgrgBGiXq5XwHZuVAxWG/RV2jC0fXD+4F4Ujp2EHRCkwxB0wjUF71hAo0QRApHuVI6yyNE4iB5vknYUnEzcZ+KZXi6bNvcvWzg8sLMknOppP5UPDx8rrq/L62WSdyxT/b20tkK9btxs4LrsVYTr53z+xU3ymqsdcRYUU8QeDXWWUuKRQ9w8/HEvc5T5thZgwkUyHuJAdLSJrt9qZkZYpW0+sKfhBGDG16dCCVxX5srgf69dH0rJhwU8ztsfw+r3D/6iknox2dkiNvS6+a/w40srq0rY56hCO1wpvQsRE3o69RTgDjCf0VBPOmTWQam+qDe6El5JM9F8ezYfzYwz/oiLfFSN3ESyoc/7Y1gXGLPWuDnkoa21I8+UXBjRPV0hl7FldCQe9Afn+at1BT5OPedDVMgdhPpMBfdyjqxpL8e/XPBPtgAFxfLG2YAIQZJCuZztuEbLLfTzWUqsRKy4tPChHFItaln2y2ryJ2vc5UzJt0f/FOwJYj7hyXD/2v+s3Poi0oZywLPiEecUoFvN4HE85fZELUDw1qA65QeuyT+O9XE65blFnS1j97E4HU7gx1S3WPhYujVIi7/9AuYfL/J4QBNQDv4u8YTnzKpbS2QsIabvOFSzuN2a+J4/zV4tYdN5udBaYm3NNsHQ2dt9HVEWI/9bE+88HGC8H+6ZTv6Kj24vVEfmYf4/TwAQAIYLs7WezqAU8XhcrZ8Sd4czfkNVdU648kLcvHvz4ODef1glwpvcOVobAspecGXdkbrRqEv3As3q8lvpvQiOi/9V3l4j1/6+jrO58/tJ9u3W1Zzj5+e7Yt12ox3O/EpG2Fb9b69CP7W4OX30rw021iW00cIeXP973EWqDJVkz7fQyXsnX2pjbUXFu3R43i8HJk+Jm8564oX12/NKMka2st79CtAY+S7o3hUBgA28f8xzPAWE9ZNaP+krXq3X2OJ364BwziZeIs/CUCvUE7y0ljs6cwSTn7PDxamjsrbfb5yq7mrQgTLye+aqwXSJU85ofqa91AW7rkwcDLt9Zw/OqpNt03jY3s3eyRqjNftpt5v26ireUUVbz/V9gSeEMiNjrd3zTP40SnsPrB1tOb0/7I62dUQ7a8WDX8Hi437+hnBadhXwDf2xSXPJvfb2giWYfWNvQDF4LUA2bQKfKhk8nES20RGc7nSt3XQAxpwcKAn9Mejm8V5Y9vcVOP4yNVUZrFfZTC4YbG3Ug9Fib47Mjbff6Rfp1c7nwpxR9nB8+Sl0z+29PO6SqPmEKUiY8ShLNTTEJ3HNgKEssiwO4qmqd8i54rkOTGFKqc1lHAkndghFw8mW4UBcx5ZVDNFUh2WCDVucByCXYtEbWMYRwjZUfVgu8OYYthynV5SQKc5vdw1b7V2urloBpyE8m9CcEpSa7CnpogGByDn1/ZFWYiYLarTYJMpmKi4tlXVGRJk989HA1MQVeFoSEZmoDF1bF8HiaNU1es3TJgNM4GI2yXma1ZvrIQSaVBzv7RGOQ40m1ldyVxGYe9q72NjMAthlPC0YS5zEEwrzWc4lq8o3xVXKtJApS/HaX/qGs+OfMUrbk/OchNl357d4s2ifaCqnlXRGBG62PDgpPtYsxpLVXTb5mmHzXrODo/CWp1WZXGbvPI9c/78WSyRfHc9vvz9dM/CKkIGdx6PzNrNeNRq3putcg2ReTRMFh4o9Jzt0xdaWHSrh3S7fTjwJlzRbBj58CUIrlRwIssyixk7VzaA3GoWt84JVP9Wum1CxIWSOYlyqmJ22y9QW1Twl7t1RyMN9Tnlqd4M3ktH3Z6ITNDor48y1xBlc/JqTc+ztOiotDjBmbTssyre+f0amdrb8Evd0pT7vLvYRwIMOCfCwObDet7Hd5hR+2HyuZ0ZiRVe4Df+VeBMBBNiFt5qhbyUtjrUnUbkDsxkselFCK6EZjIhezC5NDh89PSr6s4J4dP32QfH58T4MD+pxpVh7mhTFzjFv/aG8muF3Dot/czFvpFYGj2evnwncLT3/P7pD9SPtGaqDXez6H5Usuy4mgsoiJPV6pQR7PREhkbZBC0gwYWwViE8fPtwe+m2BfcfMLy+IZyfzSiLewBWh2+xDO7o4aQIqY4Uc7o8X1NZ8gAlSjaxWOfq7bep5G58W2Du3fcsXhv9UVwMgrTNwTq01HEuhdBGbUeSrFHWLq8xOuIuYaKJ9FIIagigbYS0NJKKaym5nHU7obapGE65pB0ZrjPcqw2FD67sMSfqERnJwcMp00vYQ4PUMJHYCRBueU2kYLqBzAb1gCZJmNCf+F4grhghb65TEK4mOE7+XaR/ioOaVy76vcvhpTcHKHDmf6kyp5SZhoNAQ95i/h1IMgIPfmQzq4rzeaWyZdSJjj5WLR7/UTJUVB/yRFiKM4iSub1YGbWyZd+tbyaUYkxYdKHH7ub5hltCeaxjC2/19fXXivzWXasXCpFF9//XnJptVTX1gnHEgnqj3g3WfK1xnOHsJ1fzhjcPLU9MLi0568j8Pp17ieyBz6npGf/hPDSYN79L5j1orW50oFNIpRyCK4puCutOEH0bWZZ+MB3MZu8VJ9pJ/PaifnXdRJqyBPxSVOUZL6eBb5GkJYx4tQyELPUNQASIqTDiyTBSpDqcgkJcqbmUX8xoXMIOGOI2hQvCuUjLyMVb7ZZFyfNzyJmUlAZFFy/+EzQUi0kZLJNpCqc8yhUjlRXze1Gi5WotQ09l86CTvXwqHmmc3IuSyRCiPl6HMVViD4pbAEs3lNAZsg75SY3JHcmI4ojCysX+uD4WdLO/rda7AQaBnZN2xAJWjbGp+0lSYEqKuJhpecwvgiWLO87SSp8p84GHW9MHGZT3UW9/7nHEe1TQs9Dnbu4Zd+7pbfbcpJi2uwyqTE0YqMdUHvGBsFXp2rOgpNj2pe6iTjyuQn7RjXnL8Qb881baWKcadl4llaW1+33eaui8BGbSYW9wVw+q8TTHpxh9k2ShfG4dhiNeGoyE5c212X6s2I05vchpq+h65+rhy+m+3a4F560tiz9RuMVecsWDj2+X72IXqNZGUst8KlFDIwx8kiAPGO4X8u3vW8GwiMztxb7s1ZdR6RlcKguicxZvveh2oSaNsJHU5l5zhGWxWRW8rSS39LYUWgFfgsTDqJ44g8NT7uebvC0Lj/gsnvFH/tieMjh21tIlfELH6iRhX+1EBn+mjNxY7Sx+b8GgaObFARzIGMEpM/YGuSid3cysBjEJOSz7FxvLV7pHulkSUABkKyBy1IVqxZEDDLuGQPkLUFT+Kp+BV/EM6dj1OF5zBaHcJCXf6XjjLjwavH10t8H97vmTficvpwRlxnppcKY7iL2Q7ZF82uZ8M/3x3UFe1RynS0tcLWOmycFyB7UBmPGH4hEoZq4IG0u090a1gT2U9XyShrW/CPrWgVuKlbGqlK5dyahI1WKRQwqB1ZHeEDRQZeDTHJDN0ivX6wJLw+TZ9YuLOCDfrOAQ2xwBOY1vvCNH6BFAjtCii2xcrbU+LoxOFxYv3jA60Na8WxSz7+WrnGejkIatc2jDvtN4V4/VyYJrjom6Hv+BtG24T75wcdyTXrz51aRyQfelhD/itclGbiU9Y8fG/XYGmUx581/JMj90rkFtmTayq4jN/ewYrL9yduZWhEEdP1nr1n68ALIFxqQJzza/zbtsu8dYjmjHOUxM1HY4sU4CRlqhua7pNE7ZKYm/kusGhFWMvh2SzCTRNnckZAcOeFYD39USo2usNA21GSofFSOQQbiGmzJ0cQ6fWilU4Cyjyek4BfKl013yep0gWCCfsURXSJseiyGTL7/UCJOs47e2GhQawtmgm+bpIO06q5W5Lh4yxelVINZvw6tTALTQHqNInCSc7iHk6qiukDJBx6ICHO5cmtXw4/Zaztbl5hLaauIsFTaUA3DMDi3nAy50v+5clg6zgojQDSoEgVgp0Ak0TPwZS4kQyr0sF2akhj/OCAwaFDZD3sJE85m6sGvd01AFhOkAHtYJjgIJG6Z0aOEqxU6VmrI7Wx36ScUSVshq5ksmmXuZ5tg3/7ihhgO/Qg8EA9SBJRtmMxQlzg7LQyC23MSO8StXxCdTWebWkuOGRdIbVCRpo5hzgrTOGUTvlc4I9z4Y3XmycvHghWXAUZhy/EyVqFHgYDcyGooRKkWVluVWqWtZrgmHnIGJ2hRVEmkFcLPOZtz1y+tMrwVLg1kkanYGgkPO0fmOCWdgux+JDsVtYTlsobSsNJMLonBbxLUF6bQKHDNtPQolYFQ2rNBzxcKw6LXY09VCR4DkGfMLQVXnfoVS8aTWEACqBDYnleqWf5N7SJPFKkzXg+JuMIye7MtVabnA+nLDAN9/TwvRhtzqLTRD5HtIVOFyFkqHJmVR2VeJ0Fdyk6WDaMZGMviyEG3HZ2GJKF6SwS5VWHatsetfp6wZ6tI+2wvgf4ZzM2Rh5hw7a9fHJKBnFq1NDUkArjO0k99RX9ey0G63/IZWW3xsv5B0UFCuDdiD2c4R/D0paOOjX8f7jS7OSWOf1xh+/+uxpl8UsiAMZxvYFQ4RDcFGJpKgOvGxGLfOaszuW/ZVMJy22jWM3qHGx9ENOVolMqoXSe6fMxgwt7nEa3Z1t6LW9tT1baiHRESpSagK4j7K8XSXL06Oifm9IDK7VxYSmhFxQ1GAYCad8zuFI7vABrjsyyRJKVe42NebmrACJtCQZm/pmK0ROYLN5X4+cCZXwUhPWu0+4D5krP4EROOFMmnBCd1gpwNBtDFHLzh5d2g/T/l8vKOARuC9Mn1p+TfoXi/XAMgzzfnXmwsD//pcgIX/Ey+4OL5mtqh0iuFdUeJX59rKoXgQ2o6Vb0T6NuVilPI2oDWeDFvv48OoMd0AuynOzN15+9owrlpKrck40cu/JolS/f/HZ5xtA6edr4f1ozi0Trk+HMlHCICyVchnN2liRr7Osc66UUZ25xrZSE1qULJoISKI7LePqZDVXn8sT+OnOTSg1At/D85YZp7FJJPsajRExY+DIzDCiMpwCmuCQPejK2NQogXea9gMGvsPdP3yZ2zE+2fjN3aWzZ4oO7Yu/vqu2mBsnhliNVPhwgLXuehIaScvvOza5Fbdb33ErAYYCz2/UHgae8fqRJFzpQGwlefQu6iko2E7x/s7lBSVJOuI7W8mwwC2sO6/G3xbghDGYlGMx1qrIuWK6WmV+hf/h/CQYLOrjCxWIP89/dG8h5238Qnq9CtzQuV+ZgCmfrUEzFz9I3UqJ2uVsjKnWyt7H3GW2v0X/zvHVNEMcq9ClyO587CoX4e4d/q9YwpeyVj/fg8l48Yj+X+2/6U0Jpeazz+7Vgy2gQbX195/U+s7pC99pC2v716u+avlsWFm/EgJTfryHV8889ROqZNrUfkt9KsVMee37Lvolt+bvHrzqmPv3FVnGKVcqBudjV7lYrtwxrV/6K9L1U3mXTS8dzWR4H7OKkEUxVTGfi1gL5hi9syH0vVbsJO8nT/F2YrXJMxiQqvgojRAxJVcTTPbGCzahB01NviyNwEwGr8TtGNtmcKS6wHM4wJdyx5MiXyUs0nPVSNBR2pIfm/301dKUegCMWKh/PxRAcpP8wOinL5G4MvB4YXpfK8krclQUqwiPp8QpTa06WBWbsZ7RqsaM9fjWk1oCtKD9Vw5Co8xDevT3s7AIZ0kL+PCxlbfh2ZsZDYfY7J9zWpAxitu5B5gWtkV4/lZBbRLptKsGZaj4/+Hs7/QyyOri03aHOtl/eiPYfcrvBv/6obv+dnB0XonLOU2206c0zVdabUq0PvrRu9HN2mVV0Pd2yEyqY382Sx5fRml/S+kCumM1TUANpqCnBzDdpPd5K6oS4yCk2ngTPex1BgmJcHJLBaUI6IknoRbERVP4U7MqKMvHcaHUGoXocMQhiFJYl8tIqiQzgApUe8EjrnDuAHAWzj6IactqsXmhArpKWrw1WSXTqdZKjRbSCkzVpNv+S1euzoGiUokyrRe7WuP0J9ZAVllwSklVQ7/V5Z84PKbNrKcX9FzEU3DK2wFSpCV1x34ByvJyMPj5CTRY43BKRY3jsw2ttJ+/Rzbn97r0C97cYOd2halHUNvG/yZORcE+qqDbWit2TsJtSR3qKDiqc4s+PrSe6rZ8EVERN77sTjdvRF+nUoFU6pPco5mCSspw/9LTMdZtv1T+05sywdG7/qLBxqSLTL5UV2bMZLMLn72NUiU9+PJmebe22xSZcZB5PFNK0ty6Mo4XvBddfo4spnxVj/Jl4tOiamte+NWL0oU/WrCopClf3uVoK/awKSQ3zpPr7ha5g/4E5cu50eK/aaTPkcXG2fpHZ+Mriz+CrVXpXoKYttHE9QxKxWlTxyo55Ekw4lg5cKhOItMJfFeXuYVTeq+yITJ0U1bUTD+NduhiZC6Yl83ftlskV8z6pkOuFEgsSByNSd8QkPszu2rVe4am70AgkeFBGzGLU6pF1bOol3TGN3TEO1rxaMkIMBA9kNj/E0cuocpA+BHj2KV4VD1wFcmIio0dOObudYnVPs63lcu5TTK2D+TkapDWjNjD0780o5AmQfifWB/m5aN2IxKTgf3UsFNmHTRt4zgL2bOXmem4T9hP50qQkO/K+cq3r30EDS/+0owOrkpYx+/6+xYXfl6dHX1H7zf92Xe4i7G1yjXny3EOEIVojln0KXWPyjVdBd2FDqo4JCfGqvFk6XaZtBUlqZzFfqO1vIo44Q5zVRNebKWrbe6Y+uJD8cuF5ZWusX9dHd1sPEcXIduf1l3Z0QXyx+LzmHjorOc+u9EbCPGM+5X9C6/ca29vb9eZ8S/N2jLe3f1FphTwMsyG0PaaDl3E4txurKJLh/5UZoU1gTnmcgs7YkrOtZASFwyRyVZQ63DNOJAKOdcOoFfPBELJAeK804YVkXrpzQJ13h7am0mCEBEFhVHyZCukC96SciEhUmvZkGXICwcGV0n46tTGwJgamvZdJ81mP1yvL0VI+EuqnLUG6S1xASNBQBgOFcHaBREzB7Z3keLOyiqsMT1b1cLFK2ycolv+6lkw5RNUgKZoB/8ERM1nZ2iwfvepyJ3I77kHoyGa5YQwUbeOKfapXiOhNLgAag54+Ny/KvWkoJwTSgTJdb9YUnIn9Kf1IX9wXa8XT/EJQAhCmUeiUIrCWUz1WwpKlQAiw/uOY5Ay1qlhwQycenDqMeCuFNL6T6XSh0dfomYZMgwvkO5Pna1gs4aCOFOoZsGfnyBZovOZHz9ayaGH6pmnQI1aZf5JSdCjGtLiKW1nh9KTykeNwmLKqaowvmjnp6z4qeFtufKr0f5iJ2AKgPV4Mv/9Wjy4tzbTiR3cF9fA3P9LSo/iC+BpVQ5b5DK7WYpWRjY9WNa3NCDEDIxQYfD45Fv7FMOxNTBufIjd4rhkmNNdngunxyxrXBqo6igaXlTII2nK/Ft8kYuZGjoXisJCDAQgZMYYT9n1IbpmC2XyJ3pHilSHl53D3aYiZK7Zpr6HiLPlb3gZGXHcPxCB+DcIzP9tzUilrOMtlFtwlHERICIl1AMRlr+J32ZnqLtd78s2d4DBUc1fCZDsKfD7CQX/nHrVHmYmgJkXD/QskFQ+ww2QcmgW6ymB1/ocf6MCOzwYIV4SN1waNgHOJhO468nAbXSTRqHnK5uTWTD1URS0DrBxNoDwrkrGnRAgieT5JiBFbuz36HYK2UKoi/UAd0TI5HYphLy49AlknPKjfKdCQof+3nYOzlSGj3dtp5O3+JA3puJxKJdwRHXINAUaUoq4tbkB2WJpYlHWJ9K4gf1aMnjJ6wmTyNljIjdlOTMDmetMgFGk0hDM1MYNiJpQQzOu64tNkST9OmuL+Ng+LNr1d+ACzzzjdy0FAN1OnATvoa8pJfhAlWWRIKggFcqZg/0kgVKe6rSWyjFjhGgJPIcRhUtJMJWlW1XxNW+bKTmZHU8Jq3LS1RDbVsb5crPRSuUiQZhgm/M44LcqWxBDX9KYnsfYrF6JyizYyrsQcTl8JlToRIePZPPbT7pra8BIeo4w8NZ1IJNqiogpFCRimODGviLzoJb1FUXHNJuo6lKVYTiK65xGuwjhWpEIEQ2NgBpDpEqnfwIrwsfE4WxlFTWiPgtjhRiF3UYigCUQHcQaF9igv69puW35iXa2qcixy1TGayJaASQLMGbtPBmdp0aR6ISohtHRb4At+WHUPEOOfyFUjlC+gavN7R1Iq2FUJ8k/bO/C1WP8SMagsyguwK970S6Q5S+Cq5o2bFijdOXlety/hzSLLJ5ZwyFHL9l2gFOS9Fo3b5Vk6aXFOA7S9NKdCdWQp0B3RtOw0ySH1Cx4bgfNdHLFVsJR2UKqpCp1NKQKu2yXC3XyQe0eBxKZa1pJFHKNGEUQWjf5ykgiW5E1lswgsIscSMlAyZSaRqhIHt8TrNOY3WONtuGwUE2sYS84xK2m6ytk5kmNaKEygNV9CNOp3oJF8fRTcfJGptMCjbxQ1ngxU7Ed3Xw7p84nz6gucsUlD2d6bpfz+xE+l8+PDd/1oGec2GGe75PFNRSnfp7Cey96tJIjwE1WIvJaOUVeH20p92AiW6gIEznCPsD+S2ZM66cLIPOdVyw3PypXAFjBXlIzdFAQvHdUpyjScM+zNPa9RJTECcOIbigpxYQHghRF+f65mA0fqRzhrL+bUKsZLlu1kBMG44rX3sjRNDtAeOJb2nONBsBIECeIVzVlCEpVjGuuP26c0iqEGAFRy0q57z+aT+I4zQi9R9wHCEBARV0USWgpmrfPI9dW5QHQDdu7gzmOtYW0JecagsCFarcDLahCZAxrww7uUx8kYEIZX/KkobDZqC7NMAttBRsfUsBUKPJIfjpFViTLYBSFn2PvxFlWZpB5U5VOgSjRlNAPylKF0Nr6HBDlUpslD7ZZXiwxrU9MgOeuOxA894oKHgW8g7xa4fvfHb4cdbpGOuZ3RFUibqBLSHwfW9G4y9CSHxerUQChGYdxBnrX8ITuTndNHuZV366drkSm2VJ+iJdtVa0MUlNRMSZ2qygRdYkaOxEyVYrPtuJOwawhXWzDLiKoElrUzfpmBM8kMryOg9eWsR/AYV9gJon/J7iyUyHpUFU0Brjyb5BSTKGFCIsK/P91ivHDao+YJ5MVp5f+PcTeEJj8u1X6OH+y+gcSRBM6MIqAFynQrjZEI1fWtAQi9d9NsNAIf7wMIi+QmLMuW9VRvi1ADrKfAQtYx5wlMcCPTvgHNoTwJCZmSLwy/jlJkzHR6O1mHgMXHhdgKdl/4cQXbOD+C/X8yqeQtl2B87Xc/uKfkyqiblT6j1ZZj1+o31ohRV35ejUgAcn8jSkTx9S8EuMJy8CocBw3cmVaFjjMtKQKK+WQon05VxYTjmsVEby06vcfOHqHJiZcwJSgWqNQgCxprQidRjngwHLcOUHExdi/dJc/1tNuRipNVO7g2fvcWLIS1CGVJk7WwQ3qylmeMAjxfQd2Kg+kCTOokRe1z5OoUpusbaXsXZLau6UKsIItPLS3Zc1MAaFTVhYZVdBMUwQUyaiWRSIkc7Bj26lTEUg01BEK6UYHUAQuBAhUY5CuLTjCIsfHSw9SZBRsato5F8JuK6UkqLparOZcicLOOmkWgoWY1QGi5ipjUSjEKg2Z7dx4pny2hMF8eJG6sF6k3/bEB42OaWs0N6iA10IqEPJ96RRB8K6bDxLZtkZmUHIa58MXjmfowuDCXiO+7UMfK6uioCYaj2RFksyzGZLQfDyihThQru0VUqexXjV8hy2cVsWHV0oM330SQg91OyRR1vc4RibLx8r7uuxgHEmaXg2OI8nTS8o1EH7NqUnJ1GvtzP3WNSm5+q39c80KvkewQTt5uq0oCvt8X4jiFKPsVlHiOinINAJG2eTrF02metaoHK7CLnI0JVuU09JeBL1y4tuER2H3lDXiUIKhKhZ6aq6sLSEzj2t4Uzmv/qanpvtEiLEYUx/0ZZrl8aYTGXCFmpo5Na/+XO1KtgR9Jcm1fca+C/jwsgWfMQ5aW+GZh7osbS3PSoyRjSUqiImWUJ2Io1imQ92ojB0DGN4GdIKzRb4ONLgILE+j4LYyx1/HhdBKn7ZnBCOPMEAch3AAgcY0cFRiOV3yaqWVzInKxsR4RSCf+pYikNr0vyLwmzIOr7SAYQCIQpRRVAYlMzIpBI4AG38tJem6FkGAP5klvOX1MJ97NjnnsChL/m9PqMZdhbQQpmqOEvWlkWurcGaodqS/SwlaFkgaT6TfGGYC9aZuHan++dslp0WmGGr0jXzdlH/UpncWE1J79S0f2Tz2B7VOWXngN53jYYm4YvNFm720Doij296zTbOadTT5Z7N9qwxhZ4CAir4jbbmlAa2xh9YVyjuZRAbazAJRcLxZSN628i4BmAdrhtDDI/P7TgayLgUE950dEl0icO47FKJdKpAucoMFBOAICk+oRiKSikUdraBUKSZvOLcDBORHedkSWFfQNu4VX4+Kd0pDvSkNRpOumttuJVpzhiaOYpecGYOnb1ZBJK4dcxrTYPxLkUZjn5mQQVAR05FjMl8UkVXdSjx2ECKaWDZtyCwleMxLqmEqDN5MeduWMJkhJLcrcnCE4GZNFhAmejK1bT8JHbsrWVGtPRy3XdnwonUdR1zZcGkGEADi9YfF7i+Oh8X8kwTxCwB4Pu7wQwDw7ZLDoeRpZ6dtiQCAAwMAQOD/bJimpl3Qlh8Vkp/GaHZsguom76+H7G7gV52JtdPAjDw0Ue62otaVIaJM3r6s/b3KE0g3sxYQJfHaSUfEKIKJ3TCJetEn7qu/DUz32CRnJi7ikKyqU51NUEN23bvGiMPtxPYGYtQy5BoAk914PJ9yMPG+wmBOdzmOjpCRLqFwRkVEXG4DvyRByIoa5Sr1kuGaQXRknNHMgSwe1XSP2x6SyZ04kO+ShfV9uK9UQqPd+rgPCyI0g7wkz4VXUjy/ZgDPkEYN84lLF8cvX3ivK3bxzJ3C6qqJOSmjAMhKsijlByWGNslwlU0DLAM3GEAB1eBQtjCjTgEWkCAusJUSIAD6ucLUDGN3e2O2zurmEYerr/XBpD6w6g6v8EAizlcrsThWJFIrPZcARuc6Q2XDB+xvYBj4PPskh22bzi/jxYaNk5lhz8QJmLHBjQWRsO1aTGC3hLdeFFaoP0QNG5pMTlcqdKcNrFoJZRqPbEDnzx/8F9i/gpG2df5PpnGosjUAC+SQBhzIho0kaGlcgUMypWQe7tjTbZEA2KsYFsI3sBpsYIEayDnifMg/4kJ1JqetCzawVH2Y1RRAbMsFT21NA5yF1C0V601Nqga8RNrDOmZqyYzvu6b422WyMDYPIYBmmwxpvtS9SpLhluoMMR/q8dY/HQ6UTIg+b4Wx6RchIvXvZFoUVTYdOVkuWLDCEjVBAIL4UUGpFwZZWBHAhDRZcgVRIPBJHBD7RTRwfS8uSN0WDxjtlnhZQVJK9XLgrEYyKkslp5EtBYUEOdLSS0mJ+Vc6DID1VsOpIE2JTcNYOL8YBYTJ0pi0fI5GPsbw+gtJ3SPc6ihV9yRUQBFIjU0+EWpCGtxHW8Z7UXg8yWxzfRZy5sx5i+eWc012y9099rKsHZR1WBuV+FNkDLtgehaMRgYzsENYiwWYQpHgiZCqmyhLKfgvXGp+C73tzAPlNIKIgHsh4jLui5KykmSJZsU2sH1BK+Kpt7BK4tGWAlFIWPQRDYDmsfAqjBDzVGKt/mK3R/I6rlzgapWWsKRnQ7fEI8iFSAg+6hTUtHq7kTVB372Q0h7GoYbHcQl1Uc4WJprtwxr1BEOXyQ6Y4qAabtxNRfMrT9Ok5Xw5L958mNx0y213JA59+4GmE7jrnhmu2ui0M4L9KUQW0S+mz0MzXRcpSrQYv4sNgUhI1KpdhzZdOm2RxKKb1RMpepj4ML3sHJxcPpNvyHAoWMIdDoyQZFSMdC++wEKLjNrqK0ek+UYy0I9zSpaIJcZYrFYlKqbaVxqMC424cF1LeLDbHg5ylToyiWo1ZymBb0aAhIiVFbhelHGKSv5DFue4aGLz3odo4hptdNEjYogxbiREXGicRDpI74A2awhxSMXHnTgezjkvAZrAeHEaZhd0uOCiSy477oRrvkZhGPCsVW6D9SqUxDNeJnikVDM63spsiw/W3167QkvH1WaT7PAj8D6yEFMutfUxzcvz9f58f/9fY+MTk1PTM7Nz8wuLS8srq2sYEOi8gUEgsddpfa2x/YUM6tDTLMS2Rce5gMKxUiokDrLarD3We62NWn7H1lhI1LRI1FChRpBiBqSrvitGpyzs3nnG2gAaLQJ/ufrULteoGFnflvZ+c0Cgb/YqCk4rY+YEeZ/Jlqpa5GisajmOxu/TmEbJ4y9bAyQAQANTAhQCACihgakGQICiDnw11J72kXghsh6vbTYdNRkHNYRUVFnBqF3Xa1yGq7NOlclq/Kvhd5TYrhM6u10xcmaz5n1VpFWRPXHafzxCeWiaMmuZeW1P3f9PV6VNIdfeOy6gaOdM9jfVPYspZLJ4oJYr+XDojiOxl04c+2iggrC2nB7laca5DBEvxMlDwq2Km5sZvk/SaHLTzZVPCTlNi9Y9ntJE508jOyQnJg2xWLvH4yQFJq5Qc3v4+YEWLTucJh7MhtPUSEytcl46ovjb1HWLmc5u4xbfPxD7+S/zcwA=) format("woff2");unicode-range:U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD}
*{box-sizing:border-box;margin:0;padding:0}
html{font-size:calc(min(100vw / 120, 100vh / 70))}
body{background:transparent;color:#fff5e8;font-family:Nunito,"Segoe UI",system-ui,sans-serif;font-weight:700;overflow:hidden;height:100vh;-webkit-font-smoothing:antialiased;user-select:none;line-height:1.3}
button,input,select{font:inherit;color:inherit}
button{cursor:pointer;border:0;background:none}
svg.ico{width:1.15em;height:1.15em;fill:none;stroke:currentColor;stroke-width:1.9;stroke-linecap:round;stroke-linejoin:round;flex:none}
::-webkit-scrollbar{width:.55rem;height:.55rem}
::-webkit-scrollbar-thumb{background:rgba(255,255,255,.18);border-radius:99rem}
::-webkit-scrollbar-track{background:transparent}

/* ---------- Scène de jeu ---------- */
#jeu{
  --night:#120c20;--panel-a:#33225a;--panel-b:#1e1538;--card-a:#30225a;--card-b:#221741;
  --line:rgba(255,255,255,.09);--trait:rgba(255,255,255,.4);--text:#fff5e8;--muted:#b9add6;
  --gold:#ffc93c;--orange:#ff8a1f;--pink:#ff5d8f;--green:#96e86a;--ink:#3b1a00;
  --display:"Lilita One","Arial Black",system-ui,sans-serif;
  --tete:rgba(30,21,56,.86);--halo1:rgba(255,138,31,.20);--halo2:rgba(255,93,143,.12);
  --btn-a:#ffd95f;--btn-b:#ffa524;--btn-o:#b55f00;--btn-t:#3b1a00;
  --sec-a:#6d4fe0;--sec-b:#4b2fb8;--sec-o:#2a1872;--sec-t:#fff;
  --act-a:#ffd95f;--act-b:#ffa524;--act-o:#b55f00;
  --une:linear-gradient(100deg,#3a1b33 0%,#6a2c1b 62%,#94500f 100%);
  position:relative;width:100vw;height:100vh;margin:0;overflow:hidden;color:var(--text);
  background:transparent;
}
#jeu.noel{
  --night:#071a10;--panel-a:#12361f;--panel-b:#0b2516;--card-a:#143a22;--card-b:#0d2a18;
  --line:rgba(222,184,96,.26);--trait:rgba(222,184,96,.5);--text:#fbf3df;--muted:#bfc8ad;
  --gold:#e8c26a;--orange:#d9a441;--pink:#e2535d;--green:#7fcf8c;--ink:#2a1505;
  --tete:rgba(8,30,18,.86);--halo1:rgba(232,194,106,.16);--halo2:rgba(200,50,60,.14);
  --btn-a:#d12a3c;--btn-b:#8f1424;--btn-o:#4d0911;--btn-t:#fff3d6;
  --sec-a:#1b4a2c;--sec-b:#0f2f1b;--sec-o:#061509;--sec-t:#f6dfa0;
  --act-a:#f6dfa0;--act-b:#d9a441;--act-o:#7a5512;
  --une:linear-gradient(100deg,#0f3a22 0%,#3d1418 60%,#6e1220 100%);
}
#win{position:absolute;left:.9rem;top:.9rem;right:.9rem;bottom:.9rem;border-radius:1.6rem;overflow:hidden;
  border:1px solid var(--line);box-shadow:0 1.5rem 4rem rgba(0,0,0,.6);
  background:radial-gradient(56rem 38rem at 88% -8%,var(--halo1),transparent 70%),radial-gradient(44rem 31rem at -5% 12%,var(--halo2),transparent 70%),var(--night);
  display:grid;grid-template-columns:14.6rem 1fr;grid-template-rows:auto 1fr}

/* ---------- En-tête ---------- */
#tete{grid-column:1/3;padding:.8rem 1rem .7rem}
.tete{display:flex;align-items:center;gap:.7rem;height:3.7rem;padding:0 .6rem 0 .9rem;background:var(--tete);border:1px solid var(--line);border-radius:1.25rem;box-shadow:0 .6rem 1.9rem rgba(0,0,0,.35)}
.marque{display:flex;align-items:center;gap:.6rem;margin-right:.5rem}
.marque img{height:2.5rem;display:block}
.marque b{font-family:var(--display);font-weight:400;font-size:1.3rem;line-height:1;display:block;text-shadow:0 .15rem 0 rgba(0,0,0,.35)}
.marque small{display:block;font-size:.72rem;color:var(--muted);font-weight:800;margin-top:.15rem}
.cherche{flex:1;max-width:32rem;position:relative}
.cherche input{width:100%;height:2.5rem;border-radius:99rem;border:1px solid var(--line);background:rgba(0,0,0,.3);padding:0 1rem 0 2.5rem;font-size:.92rem;font-weight:800;outline:none;user-select:text}
.cherche input:focus{border-color:var(--gold)}
.cherche input::placeholder{color:var(--muted)}
.cherche svg{position:absolute;left:.85rem;top:.7rem;color:var(--muted)}
.espace{flex:1}
.solde{display:flex;align-items:center;gap:.45rem;height:2.5rem;padding:0 .3rem 0 .8rem;border-radius:99rem;background:rgba(0,0,0,.3);border:1px solid var(--line)}
.solde b{font-family:var(--display);font-weight:400;font-size:1.2rem;color:var(--gold)}
.solde small{font-size:.74rem;color:var(--muted)}
.rond{width:1.95rem;height:1.95rem;border-radius:50%;display:flex;align-items:center;justify-content:center;color:var(--btn-t);background:linear-gradient(180deg,var(--btn-a),var(--btn-b));box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 .15rem 0 var(--btn-o)}
.compte{display:flex;align-items:center;gap:.55rem;height:2.5rem;padding:0 .8rem 0 .3rem;border-radius:99rem;background:rgba(0,0,0,.3);border:1px solid var(--line);text-align:left}
.compte i{width:1.95rem;height:1.95rem;border-radius:50%;background:linear-gradient(180deg,var(--sec-a),var(--sec-b));display:flex;align-items:center;justify-content:center;font-style:normal;font-family:var(--display);font-weight:400;color:var(--sec-t)}
.compte b{display:block;font-size:.86rem;font-weight:900;line-height:1.1}
.compte small{display:block;font-size:.68rem;color:var(--green);font-weight:800}
.nb{min-width:1.35rem;height:1.35rem;padding:0 .3rem;border-radius:99rem;background:var(--ink);color:var(--gold);font-size:.78rem;display:inline-flex;align-items:center;justify-content:center}
.fermer{width:2.5rem;height:2.5rem;border-radius:.8rem;background:rgba(0,0,0,.3);border:1px solid var(--line);display:flex;align-items:center;justify-content:center;color:var(--muted)}
.fermer:hover{color:#fff;background:rgba(255,93,143,.35)}

/* ---------- Boutons ---------- */
.btn{display:inline-flex;align-items:center;justify-content:center;gap:.4rem;min-height:2.6rem;padding:0 1.1rem;border-radius:.85rem;font-weight:900;font-size:1rem;white-space:nowrap;transition:transform .08s,filter .12s}
.btn:hover{filter:brightness(1.08);transform:translateY(-1px)}
.btn:active{transform:translateY(3px)}
.btn-p{color:var(--btn-t);background:linear-gradient(180deg,var(--btn-a),var(--btn-b));box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 .25rem 0 var(--btn-o),0 .6rem 1.1rem rgba(0,0,0,.3)}
.btn-s{color:var(--sec-t);background:linear-gradient(180deg,var(--sec-a),var(--sec-b));box-shadow:inset 0 2px 0 rgba(255,255,255,.22),0 .25rem 0 var(--sec-o),0 .6rem 1.1rem rgba(0,0,0,.3)}
.btn-f{color:var(--text);background:rgba(0,0,0,.3);border:1px solid var(--line)}
.btn-f:hover{border-color:var(--trait)}
.btn-sm{min-height:2.15rem;padding:0 .7rem;font-size:.84rem;border-radius:.7rem}
.btn-lg{min-height:3.3rem;font-size:1.15rem;border-radius:1rem;padding:0 1.5rem}
.btn-bloc{width:100%}
.noel .btn-p{box-shadow:inset 0 1px 0 rgba(255,255,255,.25),0 0 0 2px var(--gold),0 .25rem 0 var(--btn-o),0 .6rem 1.3rem rgba(0,0,0,.4)}
.noel .btn-s{box-shadow:inset 0 1px 0 rgba(255,255,255,.12),0 0 0 1px rgba(222,184,96,.6),0 .2rem 0 var(--sec-o)}
.lien{color:var(--gold);font-weight:900;font-size:.88rem}
.lien:hover{text-decoration:underline}

/* ---------- Colonne de gauche ---------- */
#cote{padding:0 .6rem .8rem 1rem;overflow-y:auto;display:flex;flex-direction:column}
.groupe{display:flex;align-items:center;gap:.4rem;margin:.85rem .3rem .35rem;font-family:var(--display);font-weight:400;font-size:.86rem;letter-spacing:.06em;text-transform:uppercase;color:var(--text)}
.groupe span{margin-left:auto;font-family:Nunito,sans-serif;font-weight:900;font-size:.64rem;letter-spacing:.02em;text-transform:none;padding:.12rem .45rem;border-radius:99rem;background:rgba(0,0,0,.35);border:1px solid var(--line);color:var(--gold);display:inline-flex;align-items:center;gap:.25rem}
.nav{display:flex;align-items:center;gap:.6rem;width:100%;height:2.12rem;padding:0 .7rem;margin-bottom:.12rem;border-radius:.75rem;color:var(--muted);font-size:.9rem;font-weight:800;text-align:left}
.nav:hover{color:var(--text);background:rgba(255,255,255,.06)}
.nav.on{color:var(--ink);background:linear-gradient(180deg,var(--act-a),var(--act-b));box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 .2rem 0 var(--act-o)}
.nav em{margin-left:auto;font-style:normal;font-size:.7rem;font-weight:900;padding:.05rem .4rem;border-radius:99rem;background:var(--pink);color:#fff}
.nav.on em{background:var(--ink);color:var(--gold)}
.afk{margin-top:auto;border-radius:1rem;background:rgba(0,0,0,.28);border:1px solid var(--line);padding:.65rem .75rem;font-size:.76rem;color:var(--muted)}
.afk b{display:flex;align-items:center;gap:.35rem;color:var(--text);font-size:.84rem;margin-bottom:.15rem}
.afk button{margin-top:.45rem}

/* ---------- Zone de page ---------- */
#page{overflow-y:auto;padding:.1rem 1rem 1.6rem .5rem;position:relative}
.titre{display:flex;align-items:center;gap:1rem;margin:0 0 .85rem}
.titre h2{font-family:var(--display);font-weight:400;font-size:2.15rem;line-height:1;text-shadow:0 .2rem 0 rgba(0,0,0,.35)}
.titre p{color:var(--muted);font-size:.9rem;max-width:46rem}
.monde{margin-left:auto;display:inline-flex;align-items:center;gap:.4rem;height:2rem;padding:0 .8rem;border-radius:99rem;background:rgba(0,0,0,.3);border:1px solid var(--line);font-size:.8rem;font-weight:900;color:var(--gold);white-space:nowrap}
.monde.web{color:var(--green)}
.sec{margin-top:1.5rem}
.sec-tete{display:flex;align-items:baseline;gap:.8rem;margin-bottom:.7rem}
.sec-tete h3{font-family:var(--display);font-weight:400;font-size:1.5rem;text-shadow:0 .15rem 0 rgba(0,0,0,.35)}
.sec-tete span{color:var(--muted);font-size:.86rem}
.sec-tete .lien{margin-left:auto}
.panneau{position:relative;border-radius:1.6rem;background:linear-gradient(180deg,var(--panel-a),var(--panel-b));box-shadow:0 .45rem 0 rgba(0,0,0,.3),0 1.4rem 3rem rgba(0,0,0,.35);padding:1.2rem 1.3rem}
.pastille{display:inline-flex;align-items:center;gap:.3rem;font-family:var(--display);font-weight:400;font-size:.76rem;letter-spacing:.04em;text-transform:uppercase;padding:.2rem .6rem;border-radius:99rem;background:var(--gold);color:var(--ink);white-space:nowrap}
.pastille.v{background:var(--green);color:#12330a}
.pastille.r{background:var(--pink);color:#3d0719}
.noel .pastille.r{color:#fff}
.puce{display:inline-flex;align-items:center;gap:.35rem;height:2.1rem;padding:0 .85rem;border-radius:99rem;background:rgba(0,0,0,.3);border:1px solid var(--line);font-size:.84rem;font-weight:800;color:var(--muted);white-space:nowrap}
button.puce:hover{color:var(--text)}
.puce.on{color:var(--ink);border-color:transparent;background:linear-gradient(180deg,var(--act-a),var(--act-b));box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 .15rem 0 var(--act-o)}
.outils{display:flex;align-items:center;gap:.45rem;margin-bottom:.8rem;flex-wrap:wrap}
.outils .sep{width:1px;height:1.5rem;background:var(--line);margin:0 .3rem}
.outils select{height:2.1rem;border-radius:99rem;background:rgba(0,0,0,.3);border:1px solid var(--line);padding:0 .8rem;font-size:.84rem;font-weight:800;outline:none}
.outils select option{background:#221741;color:#fff}
.outils .droite{margin-left:auto;display:flex;align-items:center;gap:.45rem;color:var(--muted);font-size:.84rem}
.bandeau{display:flex;align-items:center;gap:.6rem;margin-bottom:.8rem;padding:.5rem .9rem;border-radius:.9rem;background:rgba(0,0,0,.28);border:1px solid var(--line);border-left:.25rem solid var(--gold);font-size:.86rem;color:var(--muted)}
.bandeau b{color:var(--text)}
.bandeau.ok{border-left-color:var(--green)}
.bandeau .lien{margin-left:auto}
.grille{display:grid;gap:.9rem}
.g3{grid-template-columns:repeat(3,1fr)}.g4{grid-template-columns:repeat(4,1fr)}.g5{grid-template-columns:repeat(5,1fr)}.g6{grid-template-columns:repeat(6,1fr)}.g7{grid-template-columns:repeat(7,1fr)}
.deux{display:grid;grid-template-columns:1fr 24rem;gap:1.1rem;align-items:start}
.vide{padding:2.5rem 1rem;text-align:center;color:var(--muted);border:2px dashed var(--line);border-radius:1.2rem;font-size:.95rem}

/* ---------- Cartes ---------- */
.carte{position:relative;display:flex;flex-direction:column;border-radius:1.2rem;border:2px solid var(--line);background:linear-gradient(180deg,var(--card-a),var(--card-b));box-shadow:0 .38rem 0 rgba(0,0,0,.32);overflow:hidden;transition:transform .12s,border-color .12s}
.carte:hover{transform:none}
.carte.essai{border-color:var(--gold);box-shadow:0 .38rem 0 rgba(0,0,0,.32),0 0 1.6rem rgba(255,201,60,.25)}
.vis{position:relative;height:7.6rem;display:flex;align-items:center;justify-content:center;cursor:pointer;overflow:hidden}
.vis:before{content:"";position:absolute;left:12%;right:12%;bottom:-35%;height:95%;background:radial-gradient(closest-side,var(--c,#ff8a1f),transparent);opacity:.4}
.vis>svg.ico{position:relative;width:4.2rem;height:4.2rem;color:var(--c,#ff8a1f);stroke-width:1.35;filter:drop-shadow(0 .3rem .3rem rgba(0,0,0,.4));transition:opacity .15s}
.badge{position:absolute;top:.45rem;left:.45rem;z-index:2;display:inline-flex;align-items:center;gap:.25rem;font-family:var(--display);font-weight:400;font-size:.7rem;letter-spacing:.04em;text-transform:uppercase;padding:.16rem .5rem;border-radius:99rem;background:var(--pink);color:#fff}
.badge.d{left:auto;right:.45rem}
.badge.or{background:var(--gold);color:var(--ink)}
.badge.ok{background:var(--green);color:#12330a}
.badge.gris{background:rgba(0,0,0,.55);color:var(--text);border:1px solid var(--line)}
.corps{padding:.55rem .7rem .7rem;display:flex;flex-direction:column;gap:.28rem;flex:1}
.nom{font-size:.96rem;font-weight:900;line-height:1.15}
.sous{font-size:.76rem;color:var(--muted);line-height:1.25}
.prix{display:flex;align-items:baseline;gap:.35rem;flex-wrap:wrap}
.prix b{font-family:var(--display);font-weight:400;font-size:1.4rem;line-height:1;color:var(--gold)}
.prix s{color:var(--muted);font-size:.8rem}
.prix em{font-style:normal;font-size:.68rem;font-weight:900;padding:.05rem .4rem;border-radius:99rem;background:var(--green);color:#12330a}
.manque{font-size:.76rem;color:var(--pink);font-weight:900}
.etat{display:flex;align-items:center;gap:.3rem;font-size:.82rem;font-weight:900;color:var(--green)}
.etat.verrou{color:var(--gold)}
.actions{display:flex;gap:.4rem;margin-top:auto;padding-top:.25rem}
.actions .btn{flex:1;padding:0 .4rem}
/* Produit de la boutique web */
.prod{border-top:.25rem solid var(--c,#ff8a1f)}
.img{position:relative;height:9.2rem;display:flex;align-items:center;justify-content:center;overflow:hidden}
.img:before{content:"";position:absolute;left:10%;right:10%;bottom:-40%;height:100%;background:radial-gradient(closest-side,var(--c,#ff8a1f),transparent);opacity:.42}
.img img{position:relative;max-width:86%;max-height:88%;object-fit:contain;filter:drop-shadow(0 .4rem .5rem rgba(0,0,0,.45))}
.img.photo img{width:100%;height:100%;max-width:none;max-height:none;object-fit:cover;filter:none}
.img .repli{display:none;position:relative;width:4rem;height:4rem;color:var(--c,#ff8a1f);stroke-width:1.35}
.img.sansimg .repli{display:block}
.prod .prix b{font-size:1.45rem}
/* Suncoins */
.coin{align-items:center;text-align:center;padding:1rem .8rem .9rem;gap:.3rem;overflow:visible}
.coin.mieux{border-color:var(--gold);box-shadow:0 .38rem 0 rgba(0,0,0,.32),0 0 1.9rem rgba(255,201,60,.28)}
.coin img{height:5.6rem;filter:drop-shadow(0 .4rem .5rem rgba(0,0,0,.45))}
.coin .gros{font-family:var(--display);font-weight:400;font-size:2rem;line-height:1.05;color:var(--gold)}
.coin .det{font-size:.8rem;color:var(--muted);min-height:2.1em}
.coin .prixe{font-size:1.25rem;font-weight:900;margin:.2rem 0 .4rem}
.coin .flag{position:absolute;top:-.6rem;left:50%;transform:translateX(-50%)}
.etapes{display:grid;grid-template-columns:repeat(3,1fr);gap:.9rem;margin-top:1.1rem}
.etape{display:flex;gap:.7rem;align-items:flex-start;padding:.8rem 1rem;border-radius:1rem;background:rgba(0,0,0,.25);border:1px solid var(--line)}
.etape i{flex:none;width:2rem;height:2rem;border-radius:50%;background:var(--gold);color:var(--ink);font-family:var(--display);font-style:normal;font-weight:400;display:flex;align-items:center;justify-content:center}
.etape b{display:block;font-size:.95rem}.etape span{font-size:.8rem;color:var(--muted)}
.assure{display:flex;gap:1.2rem;flex-wrap:wrap;margin-top:.9rem;font-size:.84rem;color:var(--muted)}
.assure span{display:inline-flex;align-items:center;gap:.35rem}
.assure svg{color:var(--green)}
/* VIP */
.vipc{padding:1.2rem 1.2rem 1.1rem;gap:.5rem;overflow:visible}
.vipc.mieux{border-color:var(--gold);box-shadow:0 .38rem 0 rgba(0,0,0,.32),0 0 1.9rem rgba(255,201,60,.28)}
.vipc .haut{display:flex;align-items:center;gap:.9rem}
.vipc .haut img{height:4.6rem}
.vipc h4{font-family:var(--display);font-weight:400;font-size:1.6rem;line-height:1}
.vipc .tarif{font-family:var(--display);font-weight:400;font-size:2.1rem;color:var(--gold);line-height:1}
.vipc .tarif small{font-family:Nunito,sans-serif;font-weight:800;font-size:.84rem;color:var(--muted)}
.vipc ul{list-style:none;display:grid;grid-template-columns:1fr 1fr;gap:.3rem .8rem;margin:.4rem 0 .6rem;font-size:.86rem}
.vipc li{display:flex;gap:.35rem;align-items:flex-start}
.vipc li svg{color:var(--green);margin-top:.1em}
.vipc .an{font-size:.8rem;color:var(--muted)}
.vipc .maj{font-size:.82rem;padding:.45rem .6rem;border-radius:.7rem;background:rgba(150,232,106,.12);border:1px solid rgba(150,232,106,.35);color:var(--text)}
/* Accueil */
.une{display:grid;grid-template-columns:1.1fr .95fr 1.2fr;gap:1rem}
.une h3{font-family:var(--display);font-weight:400;font-size:1.5rem;line-height:1.1;margin:.35rem 0 .3rem}
.une p{font-size:.88rem;color:var(--muted)}
.une .ligne{display:flex;align-items:center;gap:.5rem;flex-wrap:wrap;margin-top:.6rem}
.sur{font-family:var(--display);font-weight:400;font-size:.8rem;letter-spacing:.08em;text-transform:uppercase;color:var(--gold)}
.rappel{margin-top:.8rem;padding:.65rem .75rem;border-radius:1rem;background:rgba(0,0,0,.3);border:1px solid var(--line);display:flex;align-items:center;gap:.7rem}
.rappel .minis{display:flex}
.rappel .minis img{width:2.7rem;height:2.7rem;border-radius:.6rem;object-fit:cover;background:rgba(0,0,0,.35);border:2px solid var(--panel-b);margin-right:-.6rem}
.rappel div.t{flex:1;font-size:.82rem;color:var(--muted);padding-left:.6rem}
.rappel div.t b{display:block;color:var(--text);font-size:.92rem}
.offre{background:var(--une);overflow:hidden}
.offre .enorme{font-family:var(--display);font-weight:400;font-size:4rem;line-height:.95;color:var(--gold);text-shadow:0 .25rem 0 rgba(0,0,0,.35)}
.vedette{background:var(--une);display:flex;gap:1rem;align-items:center;overflow:hidden}
.vedette img{width:13rem;max-height:11rem;object-fit:contain;filter:drop-shadow(0 .5rem .8rem rgba(0,0,0,.5))}
.tuile{position:relative;display:flex;flex-direction:column;justify-content:flex-end;height:6.2rem;padding:.7rem .85rem;border-radius:1.1rem;text-align:left;overflow:hidden;background:#2c1e4f;border-top:.25rem solid var(--c);box-shadow:0 .38rem 0 rgba(0,0,0,.32)}
.noel .tuile{background:#143a22}
.tuile:before{content:"";position:absolute;left:35%;top:0;right:0;bottom:0;background:linear-gradient(90deg,transparent,var(--c));opacity:.34}
.tuile:hover{filter:brightness(1.1)}
.tuile svg{position:absolute;right:.7rem;top:.6rem;width:2.4rem;height:2.4rem;color:#fff;opacity:.85}
.tuile b{position:relative;font-family:var(--display);font-weight:400;font-size:1.25rem}
.tuile span{position:relative;font-size:.76rem;color:var(--text);opacity:.85}
/* Cabine d'essayage */
.cabine{position:sticky;top:0;padding:1rem 1.1rem 1.1rem}
.cabine h3{display:flex;align-items:center;gap:.45rem;font-family:var(--display);font-weight:400;font-size:1.3rem}
.scene{position:relative;height:20rem;margin:.6rem 0 .7rem;border-radius:1.1rem;background:radial-gradient(60% 45% at 50% 92%,rgba(255,255,255,.14),transparent 70%),rgba(0,0,0,.3);border:1px solid var(--line);display:flex;align-items:center;justify-content:center;overflow:hidden}
.scene svg.perso{height:92%}
.scene svg.objet{width:88%}
.scene .legende{position:absolute;left:0;right:0;bottom:.4rem;text-align:center;font-size:.7rem;color:var(--muted)}
.cabine p.aide{font-size:.84rem;color:var(--muted);padding:.2rem 0 .3rem}
.cabine p.aide b{color:var(--text)}
.ess{display:flex;align-items:center;gap:.5rem;padding:.38rem 0;border-bottom:1px solid var(--line);font-size:.88rem}
.ess i{width:.7rem;height:.7rem;border-radius:50%;background:var(--c);flex:none}
.ess span{flex:1}
.ess b{font-family:var(--display);font-weight:400;color:var(--gold)}
.ess button{color:var(--muted);display:flex}
.ess button:hover{color:var(--pink)}
.total{display:flex;align-items:baseline;justify-content:space-between;margin:.7rem 0 .2rem;font-size:.95rem}
.total b{font-family:var(--display);font-weight:400;font-size:1.7rem;color:var(--gold)}
.cabine .btn{margin-top:.5rem}
/* Listes (armes permanentes, panier) */
.rang{display:flex;align-items:center;gap:.8rem;padding:.55rem .7rem;border-radius:1rem;background:rgba(0,0,0,.25);border:1px solid var(--line);margin-bottom:.5rem}
.rang img{width:4.2rem;height:3.2rem;object-fit:contain;border-radius:.5rem}
.rang img.ph{object-fit:cover}
.rang .t{flex:1;min-width:0}
.rang .t b{display:block;font-size:.95rem}
.rang .t span{font-size:.78rem;color:var(--muted)}
.rang .p{font-family:var(--display);font-weight:400;font-size:1.15rem;color:var(--gold);white-space:nowrap}
.qte{display:flex;align-items:center;gap:.3rem}
.qte button{width:1.6rem;height:1.6rem;border-radius:.45rem;background:rgba(255,255,255,.08);font-weight:900}
/* Fidélité */
.barre-f{position:relative;height:1.1rem;border-radius:99rem;background:rgba(0,0,0,.4);margin:2.2rem 0 1rem}
.barre-f i{position:absolute;left:0;top:0;bottom:0;width:4%;border-radius:99rem;background:linear-gradient(90deg,var(--btn-a),var(--btn-b))}
.barre-f span{position:absolute;top:-1.7rem;transform:translateX(-50%);font-family:var(--display);font-weight:400;font-size:.95rem;color:var(--gold)}
.barre-f em{position:absolute;top:0;bottom:0;width:2px;background:rgba(255,255,255,.35)}
.paliers{display:grid;grid-template-columns:repeat(6,1fr);gap:.8rem}
.palier{padding:.7rem .8rem;border-radius:1rem;background:rgba(0,0,0,.25);border:1px solid var(--line);font-size:.8rem;color:var(--muted)}
.palier b{display:block;font-family:var(--display);font-weight:400;font-size:1.15rem;color:var(--gold);margin-bottom:.25rem}

/* ---------- Tiroirs, voile, toasts ---------- */
#voile{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(8,5,16,.66);opacity:0;pointer-events:none;transition:opacity .18s;z-index:20}
#tiroir{position:absolute;top:0;right:0;bottom:0;width:31rem;background:linear-gradient(180deg,var(--panel-a),var(--panel-b));border-left:1px solid var(--line);box-shadow:-1.5rem 0 3rem rgba(0,0,0,.5);transform:translateX(106%);transition:transform .2s;display:flex;flex-direction:column;z-index:30}
#jeu.tiroir #voile{opacity:1;pointer-events:auto}
#jeu.tiroir #tiroir{transform:none}
#jeu.tiroir .lua>svg{opacity:.12}
body.gm .tileZone>svg.ico{opacity:0}
body.gm #jeu.tiroir .tileZone>svg.ico{opacity:.12}
.t-tete{display:flex;align-items:center;gap:.7rem;padding:1.1rem 1.2rem .8rem}
.t-tete h3{font-family:var(--display);font-weight:400;font-size:1.6rem;flex:1}
.t-corps{flex:1;overflow-y:auto;padding:0 1.2rem 1rem}
.t-pied{padding:.9rem 1.2rem 1.2rem;border-top:1px solid var(--line);background:rgba(0,0,0,.2)}
.info{padding:.6rem .8rem;border-radius:.9rem;background:rgba(0,0,0,.28);border:1px solid var(--line);border-left:.25rem solid var(--gold);font-size:.84rem;color:var(--muted);margin-bottom:.8rem}
.info b{color:var(--text)}
.info.v{border-left-color:var(--green)}
.info.r{border-left-color:var(--pink)}
.t-total{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:.7rem}
.t-total b{font-family:var(--display);font-weight:400;font-size:1.9rem;color:var(--gold)}
.pack-r{display:flex;align-items:center;gap:.7rem;padding:.6rem .7rem;border-radius:1rem;background:rgba(0,0,0,.25);border:2px solid var(--line);margin-bottom:.5rem}
.pack-r.suffit{border-color:var(--gold);box-shadow:0 0 1.4rem rgba(255,201,60,.22)}
.pack-r img{height:3rem}
.pack-r .t{flex:1}
.pack-r .t b{font-family:var(--display);font-weight:400;font-size:1.2rem;color:var(--gold);display:block;line-height:1.1}
.pack-r .t span{font-size:.76rem;color:var(--muted)}
.choix{padding:.9rem 1rem;border-radius:1.1rem;background:rgba(0,0,0,.25);border:1px solid var(--line);margin-bottom:.7rem}
.choix h4{font-size:1.02rem;font-weight:900;margin-bottom:.2rem;display:flex;align-items:center;gap:.4rem}
.choix p{font-size:.84rem;color:var(--muted);margin-bottom:.6rem}
.qr{display:flex;gap:.9rem;align-items:center}
.qr svg{width:6.4rem;height:6.4rem;background:#fff;border-radius:.6rem;padding:.35rem;flex:none}
.factice{border:1px dashed #00e5ff;color:#00e5ff;background:rgba(0,229,255,.08);border-radius:.8rem;min-height:2.4rem;width:100%;font-size:.84rem;font-weight:900}
.fiche{display:flex;align-items:center;gap:.8rem;margin-bottom:.9rem}
.fiche i{width:3.6rem;height:3.6rem;border-radius:50%;background:linear-gradient(180deg,var(--sec-a),var(--sec-b));display:flex;align-items:center;justify-content:center;font-style:normal;font-family:var(--display);font-weight:400;font-size:1.6rem;color:var(--sec-t)}
.fiche b{font-size:1.15rem;display:block}
.fiche span{font-size:.8rem;color:var(--green);display:flex;align-items:center;gap:.3rem}
.lig{display:flex;align-items:center;justify-content:space-between;gap:.6rem;padding:.6rem 0;border-bottom:1px solid var(--line);font-size:.9rem}
.lig span{color:var(--muted)}
#toasts{position:absolute;left:50%;bottom:1.8rem;transform:translateX(-50%);z-index:40;display:flex;flex-direction:column;gap:.5rem;align-items:center;pointer-events:none}
.toast{pointer-events:auto;display:flex;align-items:center;gap:.7rem;padding:.65rem .8rem .65rem 1rem;border-radius:1rem;background:#16101f;border:1px solid var(--line);border-left:.3rem solid var(--green);box-shadow:0 .8rem 2rem rgba(0,0,0,.55);font-size:.92rem;max-width:52rem;animation:monte .22s}
.toast svg{color:var(--green);width:1.3rem;height:1.3rem}
@keyframes monte{from{transform:translateY(1rem);opacity:0}}

/* ---------- Compléments ---------- */
.sc{display:inline-block;width:1.1em;height:1.1em;background:url(https://sunsetgames.fr/boutique-assets/suncoin-64.png) center/contain no-repeat;flex:none;vertical-align:-.15em}
body.sanspiece .sc{background:radial-gradient(circle at 35% 30%,#fff3b0,#ffc93c 55%,#c9820a);border-radius:50%}
.g2{grid-template-columns:repeat(2,1fr)}
.carte.caisse{flex-direction:row}
.caisse .vis{width:11rem;height:auto;flex:none}
.caisse .corps{padding:.8rem 1rem .9rem;gap:.4rem}
.caisse .nom{font-size:1.15rem}
.caisse .actions .btn{flex:none;padding:0 .9rem}
.minis2{display:flex;flex-wrap:wrap;gap:.3rem}
.mini{display:inline-flex;align-items:center;gap:.3rem;padding:.2rem .5rem;border-radius:.6rem;background:rgba(255,255,255,.07);font-size:.78rem}
.mini i{width:.7rem;height:.7rem;border-radius:50%;background:var(--c)}
@keyframes danse{0%,100%{transform:rotate(-5deg)}50%{transform:rotate(5deg)}}
.scene svg.perso.danse{animation:danse .7s ease-in-out infinite;transform-origin:50% 100%}
.kc{width:62%;height:74%;border-radius:1rem;border:2px solid rgba(255,255,255,.3);background:linear-gradient(160deg,var(--c,#3a2a5c),#120a1f 75%);display:flex;flex-direction:column;align-items:center;justify-content:flex-end;padding:.8rem;text-align:center;font-family:var(--display)}
.kc b{font-weight:400;font-size:1.25rem}
.kc small{font-family:Nunito,sans-serif;font-size:.72rem;color:var(--muted)}
.vis .ttl{position:relative;font-family:var(--display);font-size:1.15rem;color:var(--c);padding:.3rem .8rem;border-radius:.6rem;background:rgba(0,0,0,.35);border:1px solid var(--c);transition:opacity .15s}
#jeu.tiroir .lua>.ttl,#jeu.tiroir .lua>.kc{opacity:.12}
.ess small{color:var(--muted);font-size:.72rem}
.cabine .sur{display:block;margin-top:.2rem}
.cabine .manque{margin-top:.2rem}
.cabine .btn-f{min-height:2.15rem;font-size:.84rem}
.prixu{font-family:var(--display);font-weight:400;font-size:1.8rem;color:var(--gold);line-height:1}
.vedette .ligne{gap:.9rem}
.offre .ligne{margin-top:.8rem}
.t-pied .sous{text-align:center;margin-top:.55rem}
.t-corps .sur{display:block;margin:.9rem 0 .45rem}
.rang .x{color:var(--muted);display:flex}
.rang .x:hover{color:var(--pink)}
.qte b{min-width:1.2rem;text-align:center}
.lig b{text-align:right}
.lig .lien{margin-left:.5rem}
.inclus{display:flex;flex-wrap:wrap;gap:.45rem}
.carte.plus{align-items:center;justify-content:center;text-align:center;padding:1rem;gap:.6rem;border-style:dashed;box-shadow:none;background:rgba(0,0,0,.18)}
.carte.plus:hover{transform:none}
.toast .btn{margin-left:.6rem;vertical-align:middle}
.toast span{line-height:1.5}
.coin .pastille{margin-bottom:.1rem}
.coin .btn{margin-top:auto}
.vipc .btn{margin-top:auto}
.vipc .pastille{margin-bottom:.3rem}
.titre .pastille{flex:none}
.suite{display:flex;align-items:center;gap:.8rem;margin-top:1rem;padding:.8rem 1rem;border-radius:1rem;background:rgba(0,0,0,.25);border:1px solid var(--line);font-size:.9rem;color:var(--muted)}
.suite b{color:var(--text)}
.suite .btn{margin-left:auto}
.vis.haut{height:12rem}
.outils .segs{display:inline-flex;gap:.25rem;padding:.2rem;border-radius:99rem;background:rgba(0,0,0,.22);border:1px solid var(--line)}
.outils .segs .puce{height:1.75rem;padding:0 .7rem;border-color:transparent;background:transparent}
.outils .segs .puce.on{background:linear-gradient(180deg,var(--act-a),var(--act-b))}
.cabine .scene{height:34rem}
#modale{display:none}
#modale.ouverte{display:block;position:absolute;left:0;top:0;right:0;bottom:0;z-index:35}
.modale-fond{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(4,2,10,.74);display:flex;align-items:center;justify-content:center;padding:2rem;cursor:pointer}
.modale-boite{position:relative;width:60rem;max-width:92%;max-height:94%;display:flex;flex-direction:column;border-radius:1.5rem;background:linear-gradient(180deg,var(--panel-a),var(--panel-b));border:1px solid var(--line);box-shadow:0 1.5rem 4rem rgba(0,0,0,.6);padding:1rem;cursor:default;animation:monte .18s}
.modale-x{position:absolute;top:-1rem;right:-1rem;z-index:2;width:2.8rem;height:2.8rem;border-radius:50%;background:var(--pink);color:#fff;display:flex;align-items:center;justify-content:center;box-shadow:0 .3rem 0 rgba(0,0,0,.35);border:2px solid rgba(255,255,255,.25)}
.modale-x:hover{filter:brightness(1.12)}
.modale-x svg{width:1.3rem;height:1.3rem}
.modale-img{display:flex;align-items:center;justify-content:center;border-radius:1rem;background:rgba(0,0,0,.35);overflow:hidden;min-height:12rem}
.modale-img img{display:block;max-width:100%;max-height:30rem;object-fit:contain}
.modale-pied{display:flex;align-items:center;gap:1rem;padding:.9rem .3rem .1rem}
.modale-nom{flex:1;min-width:0}
.modale-nom b{display:block;font-family:var(--display);font-weight:400;font-size:1.5rem;line-height:1.1}
.modale-nom span{font-size:.84rem;color:var(--muted)}
.modale-pied .actions{margin-top:0;padding-top:0}
.modale-pied .actions .btn{flex:none;padding:0 1.4rem}
.modale-boite>.etat{padding:.4rem .3rem 0}
/* ---------- Lot 2 ---------- */
.clic{cursor:pointer}
.etoiles{display:inline-block;width:4.6rem;height:.92rem;flex:none;vertical-align:middle;overflow:visible}
.note{display:flex;align-items:center;gap:.4rem;font-size:.76rem;color:var(--muted);margin:.15rem 0 .1rem}
.toast.err{border-left-color:var(--pink)}
.toast.err svg{color:var(--pink)}
.bientot{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.8rem;min-height:18rem;text-align:center}
.bientot svg{width:3.4rem;height:3.4rem;color:var(--gold)}
.bientot b{font-family:var(--display);font-weight:400;font-size:2.4rem;color:var(--gold);text-shadow:0 .2rem 0 rgba(0,0,0,.35)}
/* Accueil compact : les rayons visibles sans défiler */
.une.v2{grid-template-columns:1fr 1.3fr .8fr}
.acc .une .panneau{padding:1rem 1.1rem}
.acc .sec{margin-top:1rem}
.acc .sec-tete{margin-bottom:.5rem}
.acc .sec-tete h3{font-size:1.3rem}
.acc .img{height:5.6rem}
.acc .corps{padding:.5rem .65rem .6rem}
.acc .nom{font-size:.9rem}
.acc .prod .sous{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.acc .note{margin:0}
.acc .prix b{font-size:1.15rem}
.acc .actions{padding-top:.35rem}
.acc .tuile{height:4.4rem}
.acc .offre .enorme{font-size:3.2rem}
.acc .vedette img{width:10rem;max-height:8.5rem}
.avent{background:var(--une);display:grid;grid-template-columns:1fr 12.5rem;grid-template-rows:auto 1fr auto;gap:.2rem 1rem;overflow:hidden}
.avent>.sur{grid-column:1/3}
.avent .case-j span{display:inline-block;font-family:var(--display);font-size:.78rem;padding:.1rem .55rem;border-radius:99rem;background:var(--pink);color:#fff;text-transform:uppercase;letter-spacing:.04em}
.avent .case-j b{display:block;font-family:var(--display);font-weight:400;font-size:2rem;line-height:1;color:var(--gold);margin:.3rem 0 .15rem;text-shadow:0 .2rem 0 rgba(0,0,0,.35)}
.avent .case-j p{font-size:.86rem;color:var(--text)}
.avent .ligne{grid-column:1;display:flex;align-items:center;gap:.6rem;margin-top:.5rem}
.avent .cases{grid-column:2;grid-row:2/4;align-self:center;display:grid;grid-template-columns:repeat(6,1fr);gap:.25rem}
.avent .cases i{font-style:normal;display:flex;align-items:center;justify-content:center;height:1.75rem;border-radius:.45rem;font-size:.72rem;font-weight:900;background:rgba(0,0,0,.3);border:1px solid var(--line);color:var(--muted)}
.avent .cases i.passee{opacity:.55}
.avent .cases i.auj{background:var(--gold);color:var(--ink);border-color:var(--gold);box-shadow:0 0 .8rem rgba(255,201,60,.5)}
.avent>.sous{grid-column:1;font-size:.74rem;color:var(--muted);align-self:end}
/* Fiche produit */
.modale-boite.fiche{width:62rem;overflow-y:auto;padding:1.4rem 1.5rem}
.modale-boite.fiche .modale-x{position:sticky;top:0;flex:none;margin:-.8rem -.9rem -2rem auto}
.modale-boite.fiche>.f-haut{flex:none}
.f-haut{display:grid;grid-template-columns:22rem 1fr;gap:1.4rem;align-items:start}
.f-haut .img{height:15rem;border-radius:1.1rem;background:rgba(0,0,0,.3);border-top:.25rem solid var(--c)}
.f-haut h3{font-family:var(--display);font-weight:400;font-size:2rem;line-height:1.05;margin:.3rem 0}
.f-haut p{font-size:.9rem;color:var(--muted);margin:.4rem 0}
.f-haut .note{font-size:.84rem}
.f-haut .ligne{display:flex;align-items:center;gap:.6rem;margin-top:.8rem}
.f-haut .ligne .prix{margin-right:auto}
.f-haut .ligne .prix b{font-size:1.9rem}
.f-stats{display:grid;grid-template-columns:repeat(3,1fr);gap:.4rem;margin:.6rem 0}
.f-stats div{padding:.45rem .6rem;border-radius:.7rem;background:rgba(0,0,0,.28);border:1px solid var(--line)}
.f-stats span{display:block;font-size:.7rem;color:var(--muted);text-transform:uppercase;letter-spacing:.04em}
.f-stats b{font-size:.92rem}
.f-pack{margin:.6rem 0;display:grid;gap:.3rem}
.f-pack>div:not(.sur){display:flex;align-items:baseline;gap:.4rem;font-size:.86rem}
.f-pack svg{color:var(--green);flex:none;align-self:center}
.f-pack span{color:var(--muted);font-size:.8rem}
.f-avis{margin-top:1.3rem;padding-top:1rem;border-top:1px solid var(--line)}
.f-avis h4{font-family:var(--display);font-weight:400;font-size:1.4rem}
.f-avis>.sous{font-size:.8rem;color:var(--muted);margin:.2rem 0 .8rem}
.f-avis .vide{padding:1.4rem 1rem}
.f-avis>.btn{margin-top:.7rem}
.resume{display:grid;grid-template-columns:10rem 1fr;gap:1.2rem;align-items:center;padding:.9rem 1rem;border-radius:1rem;background:rgba(0,0,0,.25);border:1px solid var(--line);margin-bottom:.7rem}
.moy{display:flex;flex-direction:column;align-items:center;gap:.2rem;text-align:center}
.moy b{font-family:var(--display);font-weight:400;font-size:2.6rem;line-height:1;color:var(--gold)}
.moy span{font-size:.75rem;color:var(--muted)}
.moy small{font-size:.75rem;color:var(--muted)}
.barres{display:grid;gap:.25rem}
.barres div{display:grid;grid-template-columns:1rem 1fr 2rem;gap:.5rem;align-items:center;font-size:.78rem;color:var(--muted)}
.barres i{display:block;height:.5rem;border-radius:99rem;background:rgba(255,255,255,.1);overflow:hidden}
.barres i b{display:block;height:100%;background:var(--gold);border-radius:99rem}
.barres em{font-style:normal;text-align:right}
.un-avis{padding:.7rem .2rem;border-bottom:1px solid var(--line)}
.un-avis header{display:flex;align-items:center;gap:.6rem;flex-wrap:wrap}
.un-avis header b{font-size:.92rem}
.un-avis header small{margin-left:auto;font-size:.74rem;color:var(--muted)}
.un-avis p{font-size:.88rem;margin-top:.3rem;color:var(--text);white-space:pre-line}
.verif{display:inline-flex;align-items:center;gap:.25rem;font-size:.72rem;color:var(--green)}
.verif svg{width:.85rem;height:.85rem}
/* Confirmation d'essai */
.modale-boite.test{width:34rem;padding:1.4rem 1.5rem}
.modale-boite.test h3{font-family:var(--display);font-weight:400;font-size:1.7rem;line-height:1.1;margin:.3rem 0 .5rem}
.modale-boite.test .ligne{display:flex;gap:.4rem;flex-wrap:wrap}
.modale-boite.test ul{list-style:none;display:grid;gap:.45rem;margin:.9rem 0;font-size:.88rem}
.modale-boite.test li{display:flex;gap:.45rem;align-items:flex-start}
.modale-boite.test li svg{color:var(--green);flex:none;margin-top:.15em}
.modale-boite.test .actions{display:flex;gap:.6rem;justify-content:flex-end;margin-top:.4rem}
/* VIP */
.essai7{display:flex;align-items:center;gap:1.4rem;background:var(--une);margin-bottom:1rem;overflow:hidden}
.gros7{flex:none;width:8.5rem;height:8.5rem;border-radius:1.4rem;display:flex;flex-direction:column;align-items:center;justify-content:center;background:var(--gold);color:var(--ink);box-shadow:0 .4rem 0 rgba(0,0,0,.35),0 0 2rem rgba(255,201,60,.35);transform:rotate(-4deg)}
.gros7 b{font-family:var(--display);font-weight:400;font-size:4.4rem;line-height:.9}
.gros7 span{font-family:var(--display);font-size:.9rem;text-transform:uppercase;text-align:center;line-height:1.05}
.t7 h3{font-family:var(--display);font-weight:400;font-size:1.6rem;line-height:1.1;margin:.25rem 0 .3rem}
.t7 p{font-size:.88rem;color:var(--muted)}
.t7 .ligne{display:flex;gap:.4rem;margin:.5rem 0}
.t7 .aide{font-size:.78rem}
.vipc{border-top:.3rem solid var(--c)}
.vipc h4{color:var(--c)}
.vipc .eq{font-size:.8rem;padding:.4rem .6rem;border-radius:.7rem;background:rgba(255,201,60,.1);border:1px solid rgba(255,201,60,.3)}
.vipc .eq b{color:var(--gold)}
.panneau.tab{padding:.6rem .8rem;overflow-x:auto}
table.vipt{width:100%;border-collapse:collapse;font-size:.86rem}
table.vipt th,table.vipt td{padding:.5rem .6rem;border-bottom:1px solid var(--line);text-align:center}
table.vipt thead th{font-family:var(--display);font-weight:400;font-size:1.1rem}
table.vipt tbody th{text-align:left;font-weight:700;color:var(--text)}
table.vipt tbody tr:last-child th,table.vipt tbody tr:last-child td{border-bottom:none}
table.vipt td svg{color:var(--green);width:1.1rem;height:1.1rem}
table.vipt td.non{color:var(--muted);opacity:.6}
/* ---------- Lot 3 : promos du jour, armes perm., images ---------- */
.carte.prod.en-promo{border-color:rgba(255,77,90,.75);box-shadow:0 .38rem 0 rgba(0,0,0,.32),0 0 1.1rem rgba(255,77,90,.28)}
.ruban{position:absolute;top:2.25rem;right:-2.2rem;z-index:4;width:10rem;transform:rotate(45deg);text-align:center;font-family:var(--display);font-size:.62rem;letter-spacing:.05em;text-transform:uppercase;padding:.18rem 0;background:linear-gradient(90deg,#ff3d4f,#ff7a3d);color:#fff;box-shadow:0 .2rem .5rem rgba(0,0,0,.4);pointer-events:none}
.badge.promo{font-size:1rem;padding:.22rem .6rem;background:#ff3d4f;color:#fff;box-shadow:0 .2rem 0 rgba(0,0,0,.35);border:2px solid rgba(255,255,255,.35)}
.prix.promo b{color:#ff6b6b}
.prix s,.p.promo s,.prixe.promo s{font-size:.85rem;font-weight:700;color:var(--muted);text-decoration:line-through;text-decoration-color:rgba(255,93,93,.85)}
.prix small{font-size:.8rem;color:var(--muted)}
.p.promo{color:#ff6b6b}
.fin-promo{display:flex;align-items:center;gap:.3rem;margin-top:.2rem;font-size:.72rem;font-weight:800;color:#ff8a8a}
.fin-promo svg{width:.95rem;height:.95rem}
.pastille.promo{background:#ff3d4f;color:#fff}
.dmg{position:absolute;left:.45rem;bottom:.4rem;z-index:2;display:flex;align-items:baseline;gap:.25rem;padding:.12rem .5rem;border-radius:.55rem;background:rgba(0,0,0,.6);font-size:.66rem;color:var(--muted);text-transform:uppercase;letter-spacing:.03em}
.dmg b{font-family:var(--display);font-weight:400;font-size:.95rem;color:var(--text)}
.acc .dmg{display:none}
/* Vidéos (Kill Cam) et image absente : icône propre au lieu d'un halo vide */
.vis video.ci{position:relative;max-width:90%;max-height:90%;object-fit:contain;border-radius:.6rem}
.modale-img video{display:block;max-width:100%;max-height:30rem}
.vis .repli{display:none;position:relative;width:3.6rem;height:3.6rem;color:var(--c,#ff8a1f);stroke-width:1.35;opacity:.9}
.vis.sansimg .repli{display:block}
.vis.lua .repli{display:none}
/* Inventaire : armes permanentes */
.resume-armes{display:flex;align-items:baseline;gap:.8rem;margin-bottom:.7rem;font-size:.86rem;color:var(--muted)}
.resume-armes b{font-family:var(--display);font-weight:400;font-size:1.3rem;color:var(--text)}
/* Petites tuiles (12/12/2026) : clic = activer / ranger. Le modèle 3D est un panel Lua posé sur .arme-mz */
.armes-gr{margin-top:1rem}
.armes-grt{display:flex;flex-wrap:wrap;align-items:baseline;gap:.25rem .7rem;margin-bottom:.55rem}
.armes-grt b{font-family:var(--display);font-weight:400;font-size:1.1rem;color:var(--text)}
.armes-grt span{font-size:.8rem;font-weight:800;color:var(--muted)}
.armes-grt em{font-style:normal;font-size:.8rem;font-weight:700;color:var(--gold)}
.armes-mini{display:grid;grid-template-columns:repeat(auto-fill,minmax(9.2rem,1fr));gap:.55rem}
.arme-m{position:relative;display:flex;flex-direction:column;border-radius:.8rem;border:2px solid var(--line);background:linear-gradient(180deg,var(--card-a),var(--card-b));box-shadow:0 .22rem 0 rgba(0,0,0,.3);overflow:hidden;cursor:pointer;transition:border-color .12s}
.arme-m:hover{border-color:var(--trait)}
.arme-m.on{border-color:var(--green);box-shadow:0 .22rem 0 rgba(0,0,0,.3),0 0 .7rem rgba(120,220,90,.2)}
.arme-mz{height:5.2rem;display:flex;align-items:center;justify-content:center;background:radial-gradient(circle at 50% 60%,rgba(255,255,255,.07),transparent 70%)}
.arme-mz>svg.ico{width:1.8rem;height:1.8rem;opacity:.25}
.arme-mn{padding:.35rem .55rem 0;min-height:2.5rem}
.arme-mn b{display:block;font-size:.84rem;font-weight:900;line-height:1.2;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.arme-mn span{display:block;font-size:.74rem;font-weight:800;color:var(--muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.arme-me{display:flex;align-items:center;justify-content:center;gap:.25rem;margin:.35rem .45rem .45rem;height:1.6rem;border-radius:99rem;font-size:.74rem;font-weight:900;background:rgba(0,0,0,.3);color:var(--muted)}
.arme-me svg.ico{width:.85rem;height:.85rem}
.arme-m:hover .arme-me{background:var(--pink);color:#fff}
.arme-m.on .arme-me{background:var(--green);color:#12330a}
.arme-m.on:hover .arme-me{background:rgba(0,0,0,.45);color:var(--text)}
.arme-me i{font-style:normal;display:inline-flex;align-items:center;gap:.25rem}
.arme-me .h,.arme-m.on:hover .arme-me .o{display:none}
.arme-m.on:hover .arme-me .h{display:inline-flex}
.vitrine-armes{margin-top:1.6rem;padding-top:1.2rem;border-top:1px solid var(--line)}
.tete-v{display:flex;align-items:center;gap:1rem;margin-bottom:.8rem}
.tete-v>div{flex:1;min-width:0}
.tete-v h3{font-family:var(--display);font-weight:400;font-size:1.6rem;line-height:1.1;margin:.2rem 0}
.tete-v p{font-size:.86rem;color:var(--muted)}
.tete-v p b{color:#ff8a8a}
.tete-v .btn{flex:none}
/* Suncoins : promo du jour */
.bandeau.promo-j{border-left-color:#ff3d4f;background:rgba(255,61,79,.1)}
.offre.promo-j{box-shadow:inset 0 0 0 2px rgba(255,61,79,.55)}
.carte.coin.en-promo{border-color:rgba(255,77,90,.75)}
.coin .avant{font-size:.74rem;color:var(--muted);text-decoration:line-through;margin-top:-.15rem}
/* Fiche produit et accueil */
.fiche .f-haut .img{overflow:hidden}
.vedette>span.clic{flex:none;display:flex}
/* ---------- Caisse mystère ---------- */
@keyframes cm-tourne{to{transform:rotate(360deg)}}
@keyframes cm-brille{0%,62%{left:-60%}100%{left:130%}}
@keyframes cm-pouls{50%{opacity:.35}}
@keyframes cm-attente{to{background-position:-40rem 0}}
.cm-nav{color:var(--gold);background:rgba(255,201,60,.07);border:1px solid rgba(255,201,60,.28)}
.cm-nav:hover{color:#fff;background:rgba(255,201,60,.14)}
.cm-nav.on{border-color:transparent}
.cm-nav span{white-space:nowrap}
.bandeau .btn{margin-left:auto}
.cm-brille{position:relative;overflow:hidden}
.cm-brille:after{content:"";position:absolute;top:-20%;bottom:-20%;left:-60%;width:30%;background:linear-gradient(90deg,transparent,rgba(255,255,255,.55),transparent);transform:skewX(-20deg);animation:cm-brille 3.4s ease-in-out infinite;pointer-events:none}
.cmz{position:relative;display:flex;align-items:center;justify-content:center;overflow:hidden}
.cmz:before{content:"";position:absolute;left:10%;right:10%;bottom:-38%;height:96%;background:radial-gradient(closest-side,var(--c,#ffc93c),transparent);opacity:.42;pointer-events:none}
.cmz>svg.ico{position:relative;width:4.4rem;height:4.4rem;color:var(--c,#ffc93c);stroke-width:1.35;filter:drop-shadow(0 .3rem .3rem rgba(0,0,0,.4))}
.cmz img.ci,.cmz video.ci{position:relative;max-width:88%;max-height:88%;object-fit:contain}
.cm-rayons{position:absolute;left:50%;top:50%;width:24rem;height:24rem;margin:-12rem 0 0 -12rem;border-radius:50%;background:repeating-conic-gradient(var(--c,#ffc93c) 0deg 5deg,transparent 5deg 15deg);-webkit-mask-image:radial-gradient(closest-side,#000 15%,transparent 100%);opacity:.2;animation:cm-tourne 40s linear infinite;pointer-events:none;will-change:transform}
.cm .bandeau{margin:1rem 0 0}
/* Page d'une caisse */
.cm-retour{margin:0 0 .9rem;font-size:.95rem}
.cm-retour svg{transform:scaleX(-1)}
.cm-retour:hover{border-color:var(--gold);color:var(--gold)}
.cm-fiche{position:relative;display:grid;grid-template-columns:1fr 1.15fr;gap:1.3rem;padding:1.1rem;border-radius:1.6rem;background:linear-gradient(180deg,var(--panel-a),var(--panel-b));border:1px solid var(--line);box-shadow:0 .45rem 0 rgba(0,0,0,.3),0 1.4rem 3rem rgba(0,0,0,.35)}
.cm-grand{height:22rem;border-radius:1.2rem;background:rgba(0,0,0,.25);border:1px solid var(--line)}
.cm-grand>svg.ico{width:7rem;height:7rem}
.cm-info{display:flex;flex-direction:column;justify-content:center;padding:.4rem .4rem .4rem 0}
.cm-info h2{font-family:var(--display);font-weight:400;font-size:2.6rem;line-height:1.05;margin:.25rem 0 .35rem;text-shadow:0 .2rem 0 rgba(0,0,0,.35)}
.cm-info p{color:var(--muted);font-size:.9rem;max-width:36rem}
.cm-chances{margin:.8rem 0 .2rem}
.cm-barre{display:flex;height:.7rem;border-radius:99rem;overflow:hidden;background:rgba(0,0,0,.35);border:1px solid var(--line)}
.cm-barre i{height:100%;background:var(--c);box-shadow:inset 0 2px 0 rgba(255,255,255,.3)}
.cm-leg{display:flex;flex-wrap:wrap;gap:.3rem .9rem;margin-top:.45rem;font-size:.78rem;color:var(--muted)}
.cm-leg span{display:inline-flex;align-items:center;gap:.3rem}
.cm-leg i{width:.6rem;height:.6rem;border-radius:50%;background:var(--c);box-shadow:0 0 .45rem var(--c)}
.cm-leg b{color:var(--text)}
.cm-regl{display:flex;align-items:center;gap:.5rem;flex-wrap:wrap;margin:.8rem 0}
.cm-lab{font-size:.84rem;color:var(--muted)}
.cm-regl .segs{display:inline-flex;gap:.25rem;padding:.2rem;border-radius:99rem;background:rgba(0,0,0,.22);border:1px solid var(--line)}
.cm-regl .segs .puce{height:1.85rem;padding:0 .75rem;border-color:transparent;background:transparent}
.cm-regl .segs .puce.on{background:linear-gradient(180deg,var(--act-a),var(--act-b))}
.cm-cta{display:flex;align-items:center;gap:.9rem;flex-wrap:wrap}
.cm-ouvrir{min-width:19rem}
.cm-px{display:inline-flex;align-items:center;gap:.25rem;margin-left:.5rem;padding:.12rem .6rem;border-radius:99rem;background:rgba(0,0,0,.16)}
.cm-note{display:flex;align-items:center;gap:.4rem;margin-top:.75rem;font-size:.8rem;color:var(--muted)}
.cm-note svg{color:var(--green)}
.cml{position:relative;display:flex;flex-direction:column;border-radius:1rem;border:2px solid var(--line);border-bottom:.25rem solid var(--c);background:linear-gradient(180deg,var(--card-a),var(--card-b));overflow:hidden}
.cml-vis{height:7.4rem}
.cml-vis:before{opacity:.55}
.cml-p{position:absolute;top:.4rem;right:.4rem;z-index:2;font-size:.72rem;font-weight:900;padding:.1rem .45rem;border-radius:99rem;background:rgba(0,0,0,.6);color:var(--text)}
.cml-c{padding:.45rem .6rem .55rem}
.cml .nom{font-size:.84rem;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.cml .sous{font-weight:900;font-size:.72rem}
/* Ouverture : fenêtre de hauteur fixe, la roulette Lua se pose sur les .roue */
.cm-ouv{cursor:default;background:radial-gradient(closest-side,rgba(0,0,0,.35),rgba(4,2,10,.86))}
.cm-ouv-b{position:relative;width:80rem;max-width:96%;height:44rem;max-height:96%;display:flex;flex-direction:column;border-radius:1.6rem;background:linear-gradient(180deg,var(--panel-a),var(--panel-b));border:1px solid var(--line);box-shadow:0 1.5rem 4rem rgba(0,0,0,.6),0 0 5rem rgba(0,0,0,.4);padding:1.1rem 1.4rem 1.2rem}
.cm-ouv-b.entree{animation:monte .18s}
.cm-ouv-b:before{content:"";position:absolute;left:20%;right:20%;top:15%;bottom:25%;background:radial-gradient(closest-side,var(--c),transparent);opacity:.16;pointer-events:none}
.cm-ouv-t{position:relative;flex:none;height:3.6rem;display:flex;align-items:center;justify-content:space-between;gap:1rem}
.cm-ouv-t h3{font-family:var(--display);font-weight:400;font-size:2rem;line-height:1.05;text-shadow:0 .2rem 0 rgba(0,0,0,.35)}
.cm-ouv-t .modale-x{position:static}
.cm-roues{position:relative;flex:1;min-height:0;display:flex;flex-direction:column;justify-content:center;gap:.9rem}
.roue{position:relative;flex:none;height:14rem;border-radius:1rem;background:rgba(0,0,0,.4);border:1px solid var(--line);box-shadow:inset 0 .3rem 1.2rem rgba(0,0,0,.45)}
.n2 .roue{height:11rem}.n3 .roue{height:8rem}.n4 .roue{height:6rem}.n5 .roue{height:4.7rem}
.roue.attente{background:linear-gradient(90deg,rgba(0,0,0,.4) 0,rgba(255,255,255,.06) 20rem,rgba(0,0,0,.4) 40rem) 0 0/40rem 100% repeat-x;animation:cm-attente 1.2s linear infinite}
.fl{position:absolute;left:50%;z-index:3;width:0;height:0;margin-left:-.7rem;border:.7rem solid transparent}
.fl.h{top:-.75rem;border-top-color:var(--gold);filter:drop-shadow(0 0 .35rem var(--gold))}
.fl.b{bottom:-.75rem;border-bottom-color:var(--gold);filter:drop-shadow(0 0 .35rem var(--gold))}
.n3 .fl,.n4 .fl,.n5 .fl{margin-left:-.45rem;border-width:.45rem}
.n3 .fl.h,.n4 .fl.h,.n5 .fl.h{top:-.5rem}.n3 .fl.b,.n4 .fl.b,.n5 .fl.b{bottom:-.5rem}
.roue-c{position:absolute;left:0;top:0;right:0;bottom:0;border-radius:1rem;overflow:hidden}
.roue.demo:after{content:"";position:absolute;left:50%;top:.3rem;bottom:.3rem;width:.2rem;margin-left:-.1rem;z-index:2;border-radius:99rem;background:var(--gold);box-shadow:0 0 .6rem var(--gold)}
.roue.demo .roue-c:before,.roue.demo .roue-c:after{content:"";position:absolute;top:0;bottom:0;width:14%;z-index:2;pointer-events:none}
.roue.demo .roue-c:before{left:0;background:linear-gradient(90deg,rgba(0,0,0,.75),transparent)}
.roue.demo .roue-c:after{right:0;background:linear-gradient(270deg,rgba(0,0,0,.75),transparent)}
.bande{display:flex;gap:.5rem;height:100%;padding:.5rem;will-change:transform}
.rc{position:relative;flex:none;width:11.4rem;height:100%;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.3rem;padding:.4rem;border-radius:.75rem;background:linear-gradient(180deg,rgba(255,255,255,.07),rgba(0,0,0,.25));border:1px solid var(--line);border-bottom:.22rem solid var(--c);overflow:hidden;text-align:center;transition:opacity .3s,box-shadow .3s}
.rc:before{content:"";position:absolute;left:5%;right:5%;bottom:-45%;height:90%;background:radial-gradient(closest-side,var(--c),transparent);opacity:.45}
.rc svg.ico{position:relative;width:45%;height:45%;color:var(--c);stroke-width:1.4}
.rc b{position:relative;font-size:.8rem;line-height:1.1;max-width:100%;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.n2 .rc{width:9.2rem}.n3 .rc{width:6.8rem}.n4 .rc{width:5.2rem}.n5 .rc{width:4.1rem}
.n4 .rc b,.n5 .rc b{display:none}
.bande.fin .rc{opacity:.32}
.bande.fin .rc.win{opacity:1;box-shadow:0 0 0 2px var(--c),0 0 1.8rem var(--c)}
.cm-ouv-p{position:relative;flex:none;height:8.6rem;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.8rem;padding-top:.4rem}
.cm-attente{color:var(--muted);font-size:.95rem;animation:cm-pouls 1.4s ease-in-out infinite}
.cm-err{color:var(--pink);font-weight:900}
.cm-g{display:flex;align-items:center;gap:.55rem;padding:.4rem .9rem .4rem .7rem;border-radius:.8rem;background:rgba(0,0,0,.32);border:1px solid var(--c);box-shadow:0 0 1rem rgba(0,0,0,.3),inset 0 0 1.2rem rgba(0,0,0,.25)}
.cm-g i{width:.75rem;height:.75rem;border-radius:50%;background:var(--c);box-shadow:0 0 .7rem var(--c);flex:none}
.cm-g b{display:block;font-size:.92rem;line-height:1.1}
.cm-g span{font-size:.72rem;font-weight:900;color:var(--c)}
.cm-ouv-a{display:flex;gap:.6rem;align-items:center}
/* Liste des caisses façon Hellcase : le visuel détouré, le nom, le prix en pastille (pas de tuile) */
.cm-sec{margin-top:1.6rem}
.cm>.cm-sec:first-child{margin-top:.2rem}
.cm-titre{display:flex;align-items:center;justify-content:center;gap:.5rem;font-family:var(--display);font-weight:400;font-size:1.7rem;margin-bottom:.4rem;text-shadow:0 .15rem 0 rgba(0,0,0,.35)}
.cm-titre svg{color:var(--gold);width:1.5rem;height:1.5rem}
.cm-liste{display:grid;grid-template-columns:repeat(5,1fr);gap:.6rem 1rem}
.cmh{position:relative;display:flex;flex-direction:column;align-items:center;gap:.35rem;padding:.4rem .4rem .8rem;border-radius:1.2rem;text-align:center;transition:background .15s}
.cmh:hover{background:radial-gradient(closest-side,rgba(255,255,255,.07),transparent)}
.cmh-vis{position:relative;display:block;width:100%;height:12.5rem}
.cmh-vis:before{content:"";position:absolute;left:18%;right:18%;top:22%;bottom:8%;border-radius:50%;background:var(--c);opacity:.22;filter:blur(1.6rem);transition:opacity .2s}
.cmh-img{position:relative;display:block;width:100%;height:100%;object-fit:contain;filter:drop-shadow(0 .6rem .8rem rgba(0,0,0,.45));transition:transform .2s}
.cmh:hover .cmh-img{transform:translateY(-.35rem) scale(1.05)}
.cmh:hover .cmh-vis:before{opacity:.45}
.cmh .badge{top:.6rem}
.cmh-nom{font-size:1.05rem;font-weight:900;line-height:1.15}
.cmh-prix{display:inline-flex;align-items:center;gap:.3rem;min-width:6.5rem;justify-content:center;padding:.38rem .9rem;border-radius:.6rem;font-family:var(--display);font-weight:400;font-size:1.15rem;color:#fff;background:rgba(0,0,0,.45);box-shadow:inset 0 0 0 2px var(--c),0 0 1rem rgba(0,0,0,.3);transition:background .15s,color .15s}
.cmh-prix s{font-family:Nunito,sans-serif;font-weight:800;font-size:.75rem;color:var(--muted)}
.cmh-prix svg{width:1rem;height:1rem}
.cmh:hover .cmh-prix{background:var(--c);color:#14090a}
.cmh:hover .cmh-prix s{color:rgba(0,0,0,.55)}
.cm-grand{position:relative;display:flex;align-items:center;justify-content:center;overflow:hidden}
.cm-grand:before{content:"";position:absolute;left:20%;right:20%;top:20%;bottom:10%;border-radius:50%;background:var(--c,#ffc93c);opacity:.3;filter:blur(2.4rem)}
.cm-grand-img{position:relative;max-width:92%;max-height:92%;object-fit:contain;filter:drop-shadow(0 .8rem 1rem rgba(0,0,0,.5))}
.cm-info .sur{display:flex;align-items:center;gap:.35rem}
.cm-grand .cm-rayons{width:34rem;height:34rem;margin:-17rem 0 0 -17rem;opacity:.26}
.cm-grand .badge.d{top:.9rem;right:.9rem;font-size:.85rem}
.cm-gains{display:flex;gap:.5rem;justify-content:center;flex-wrap:wrap;max-width:100%}

/* Reroll : améliorations d'armes (addon sunseteasy_ameliorations). Fiche d'un reroll = panneau Lua sur .am-zone */
.rr-nav{color:#c995ff;background:rgba(163,91,255,.08);border:1px solid rgba(163,91,255,.35)}
.rr-nav:hover{color:#fff;background:rgba(163,91,255,.16)}
.rr-nav.on{border-color:transparent}
.rr-nav span{white-space:nowrap}
.am-servs{display:grid;grid-template-columns:1fr 1fr;gap:1rem;margin-top:.5rem}
.am-serv{position:relative;display:flex;align-items:center;gap:1rem;padding:1.1rem 1.2rem;border-radius:1.2rem;text-align:left;background:rgba(0,0,0,.32);overflow:hidden;transition:transform .15s}
.am-serv:before{content:"";position:absolute;top:0;left:0;right:0;bottom:0;border-radius:inherit;border:2px solid var(--c);opacity:.45;transition:opacity .15s;pointer-events:none}
.am-serv:after{content:"";position:absolute;left:-2rem;top:50%;width:10rem;height:10rem;margin-top:-5rem;border-radius:50%;background:var(--c);opacity:.16;filter:blur(2rem);pointer-events:none}
.am-serv:hover{transform:translateY(-2px)}
.am-serv:hover:before{opacity:1}
.am-ico{position:relative;z-index:1;flex:none;width:3.8rem;height:3.8rem;border-radius:1rem;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.4);box-shadow:inset 0 0 0 2px var(--c);color:var(--c)}
.am-ico svg{width:2.1rem;height:2.1rem}
.am-txt{position:relative;z-index:1;flex:1;display:flex;flex-direction:column;gap:.25rem;min-width:0}
.am-txt b{font-family:var(--display);font-weight:400;font-size:1.4rem;line-height:1.1}
.am-txt span{color:var(--muted);font-size:.92rem;font-weight:700}
.am-serv .cmh-prix{position:relative;z-index:1;flex:none}
.am-cta{position:relative;z-index:1;flex:none;padding:.5rem 1rem;border-radius:.65rem;background:var(--c);color:#15120b;font-weight:900;font-size:.95rem;transition:filter .15s}
.am-serv:hover .am-cta{filter:brightness(1.15)}
.am-zone{position:relative;min-height:15rem;border-radius:1.2rem;display:flex;align-items:center;justify-content:center;color:var(--muted);font-weight:800}

/* Reroll : fiches dans la page (app-ingame.js, vRerollArme et vRerollCouleurs).
   --c = couleur du reroll, --r = couleur de la rareté allumée ou gagnée, --k = couleur d'une ligne ou d'une carte, --q = sa rareté */
.rr{display:flex;flex-direction:column;min-height:100%}
.rr .cm-retour{align-self:flex-start}
.rr-tete{display:flex;align-items:baseline;justify-content:space-between;gap:.7rem;min-height:1.9rem;padding:0 .2rem}
.rr-tete h3{margin:0;font-family:var(--display);font-weight:400;font-size:1.3rem}
.rr-tete span{color:var(--muted);font-size:.82rem;font-weight:800}
.rr-tete.g{justify-content:flex-start;margin-bottom:.5rem}
.rr-art{flex:none;width:6.4rem;height:6.4rem;object-fit:contain;filter:drop-shadow(0 .5rem .7rem rgba(0,0,0,.45))}
.rr-vide{display:flex;flex-direction:column;align-items:center;gap:.7rem}
.rr-vide b{font-family:var(--display);font-weight:400;font-size:1.5rem;color:var(--text)}

/* Reroll d'arme : tes armes, la scène, les raretés */
.rr-f{display:grid;grid-template-columns:20.5rem minmax(0,1fr) 23rem;gap:1.1rem;align-items:stretch;flex:1;min-height:45rem}
.rr-col{display:flex;flex-direction:column;gap:.55rem;min-width:0}
.rr-arme{display:flex;align-items:center;gap:.75rem;padding:.4rem .7rem .4rem .4rem;border-radius:1rem;text-align:left;color:var(--text);background:linear-gradient(180deg,var(--card-a),var(--card-b));border:2px solid transparent;box-shadow:inset 0 0 0 1px var(--line);transition:border-color .12s,opacity .12s}
.rr-arme:hover:not(:disabled){border-color:var(--trait)}
.rr-arme.on{border-color:var(--gold);box-shadow:0 .3rem 1.2rem rgba(0,0,0,.35)}
.rr-arme:disabled{opacity:.5;cursor:default}
.rr-arme.on:disabled{opacity:1}
.rr-arme-t{flex:1;min-width:0;display:flex;flex-direction:column;gap:.12rem}
.rr-arme-t b{font-family:var(--display);font-weight:400;font-size:1.12rem;line-height:1.15;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rr-arme-t span{font-size:.8rem;font-weight:800;color:var(--muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rr-im{position:relative;flex:none;display:flex;align-items:center;justify-content:center}
.rr-im img{width:100%;height:100%;object-fit:contain;filter:drop-shadow(0 .35rem .45rem rgba(0,0,0,.55))}
.rr-im .tileZone{display:flex;align-items:center;justify-content:center;color:var(--muted)}
.rr-im.pt{width:6.6rem;height:4.1rem;border-radius:.7rem;background:rgba(0,0,0,.28)}
.rr-im.pt .tileZone{width:4.1rem;height:4.1rem}
.rr-im.pt svg{width:2rem;height:2rem;opacity:.5}
.rr-im.gd{width:40rem;max-width:88%;height:19rem}
.rr-im.gd img{filter:drop-shadow(0 1.1rem 1.2rem rgba(0,0,0,.6))}
.rr-im.gd .tileZone{width:19rem;height:19rem}
.rr-im.gd svg{width:7rem;height:7rem;opacity:.35}
.rr-pg{display:flex;align-items:center;justify-content:center;gap:.8rem;color:var(--muted);font-weight:800;font-size:.85rem}
.rr-pg .btn:first-child svg{transform:scaleX(-1)}
.rr-pg .btn:disabled{opacity:.35;cursor:default}

.rr-scene{position:relative;overflow:hidden;display:flex;flex-direction:column;gap:.7rem;min-width:0;padding:1.1rem 1.3rem .9rem;border-radius:1.5rem;background:linear-gradient(180deg,var(--panel-a),var(--panel-b));box-shadow:inset 0 0 0 1px var(--line),0 .45rem 0 rgba(0,0,0,.3)}
.rr-scene:before{content:"";position:absolute;left:50%;top:50%;width:50rem;height:34rem;margin:-17rem 0 0 -25rem;border-radius:50%;background:radial-gradient(closest-side,var(--r),transparent);opacity:.2;pointer-events:none;transition:opacity .3s}
.rr-scene.tire:before{opacity:.34}
.rr-scene.fini:before{opacity:.4}
.rr-scene>*{position:relative}
.rr-s-tete{display:flex;align-items:center;gap:1rem}
.rr-s-t{flex:1;min-width:0}
.rr-s-t h2{margin:0;font-family:var(--display);font-weight:400;font-size:2.7rem;line-height:1}
.rr-s-t p{margin:.35rem 0 0;color:var(--muted);font-weight:700;font-size:.95rem}
.rr-prix{flex:none;display:flex;flex-direction:column;align-items:flex-end}
.rr-prix b{display:flex;align-items:center;gap:.35rem;font-family:var(--display);font-weight:400;font-size:1.9rem;color:var(--gold)}
.rr-prix span{color:var(--muted);font-size:.8rem;font-weight:800}

.rr-plateau{position:relative;flex:1;min-height:23rem;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:.5rem}
.rr-an,.rr-rayons,.rr-flash,.rr-eclats{position:absolute;left:50%;top:42%;pointer-events:none}
.rr-an{border-radius:50%;border:2px dashed var(--r);opacity:.3;animation:cm-tourne 40s linear infinite;transition:opacity .3s}
.rr-an.a1{width:26rem;height:26rem;margin:-13rem 0 0 -13rem}
.rr-an.a2{width:38rem;height:38rem;margin:-19rem 0 0 -19rem;opacity:.15;animation-duration:70s;animation-direction:reverse}
.rr-scene.tire .rr-an.a1{opacity:.75;animation-duration:2.2s}
.rr-scene.tire .rr-an.a2{opacity:.4;animation-duration:3.6s}
.rr-rayons{width:46rem;height:46rem;margin:-23rem 0 0 -23rem;border-radius:50%;background:repeating-conic-gradient(var(--r) 0deg 5deg,transparent 5deg 20deg);-webkit-mask-image:radial-gradient(closest-side,#000 18%,transparent 74%);mask-image:radial-gradient(closest-side,#000 18%,transparent 74%);opacity:0;transition:opacity .4s}
.rr-scene.fini .rr-rayons{opacity:.14;animation:cm-tourne 36s linear infinite}
.rr-scene.fini.grand .rr-rayons{opacity:.3;animation-duration:18s}
.rr-flash{width:10rem;height:10rem;margin:-5rem 0 0 -5rem;border-radius:50%;background:radial-gradient(closest-side,#fff,var(--r) 45%,transparent 70%);animation:rr-flash .9s ease-out both}
.rr-eclats{width:0;height:0}
.rr-eclats i{position:absolute;left:-.25rem;top:-.25rem;width:.55rem;height:.55rem;border-radius:.12rem;background:var(--r);animation:rr-eclat var(--t) cubic-bezier(.15,.7,.3,1) both}
.rr-eclats i:nth-child(3n){background:#fff}
.rr-eclats i:nth-child(3n+1){background:var(--gold)}
.rr-scene.tire .rr-im.gd img{animation:rr-secoue .45s ease-in-out infinite}
.rr-scene.neuf .rr-im.gd img{animation:rr-pop .7s cubic-bezier(.2,1.4,.4,1) both}
.rr-gain{display:flex;flex-direction:column;align-items:center;gap:.15rem;min-height:5.6rem;text-align:center}
.rr-g-r{font-family:var(--display);font-weight:400;font-size:1.1rem;letter-spacing:.1em;text-transform:uppercase;color:var(--muted)}
.rr-g-v{font-family:var(--display);font-weight:400;font-size:2.5rem;line-height:1.05;text-shadow:0 .2rem 0 rgba(0,0,0,.35)}
.rr-scene.tire .rr-g-r,.rr-scene.fini .rr-g-r{color:var(--r)}
.rr-scene.fini .rr-g-v{font-size:3rem;text-shadow:0 .2rem 0 rgba(0,0,0,.35),0 0 1.6rem var(--r)}
.rr-scene.neuf .rr-gain{animation:rr-pop .6s cubic-bezier(.2,1.4,.4,1) both}
.rr-g-a{display:inline-flex;align-items:center;gap:.35rem;margin-top:.35rem;padding:.25rem .85rem;border-radius:99rem;background:rgba(0,0,0,.45);box-shadow:inset 0 0 0 1px var(--r);color:var(--r);font-weight:900;font-size:.85rem}

.rr-bas{display:flex;align-items:stretch;gap:.8rem}
.rr-act{flex:1;min-width:0;display:flex;flex-direction:column;justify-content:center;gap:.2rem;padding:.55rem 1rem;border-radius:1rem;background:rgba(0,0,0,.3);box-shadow:inset 0 0 0 1px var(--line)}
.rr-act small{display:flex;align-items:center;gap:.5rem;color:var(--muted);font-size:.8rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rr-act b{font-family:var(--display);font-weight:400;font-size:1.35rem;line-height:1.15;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rr-chip{padding:.06rem .55rem;border-radius:99rem;font-size:.72rem;font-weight:900;color:var(--k);background:rgba(0,0,0,.3);box-shadow:inset 0 0 0 1px var(--k)}
.rr-verdict.haut{color:var(--green)}
.rr-verdict.bas{color:var(--pink)}
.rr-cta{flex:1.35;display:flex;align-items:center;justify-content:center;gap:.8rem;min-height:4.3rem;padding:0 1.2rem;border-radius:1.1rem;font-family:var(--display);font-weight:400;font-size:1.6rem;white-space:nowrap;color:var(--ink);background:linear-gradient(180deg,var(--act-a),var(--act-b));box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 .3rem 0 var(--act-o),0 .8rem 1.4rem rgba(0,0,0,.35);transition:transform .08s,filter .12s}
.rr-cta:hover:not(:disabled){filter:brightness(1.07)}
.rr-cta:active:not(:disabled){transform:translateY(.15rem)}
.rr-cta:disabled{filter:grayscale(.7) brightness(.75);cursor:default}
.rr-cta.conf{color:#2a0508;background:linear-gradient(180deg,#ffa0a0,#e2535d);box-shadow:inset 0 2px 0 rgba(255,255,255,.4),0 .3rem 0 #7a1420,0 .8rem 1.4rem rgba(0,0,0,.35)}
.rr-px{display:inline-flex;align-items:center;gap:.3rem;padding:.18rem .7rem;border-radius:99rem;background:rgba(0,0,0,.74);color:#fff;font-size:1.2rem}
.rr-note{margin:0;min-height:1.15rem;text-align:center;color:var(--muted);font-size:.8rem;font-weight:700}
.rr-note .manque{font-size:.82rem}

.rr-p{position:relative;flex:1 1 5.1rem;max-height:7.6rem;display:flex;align-items:center;gap:.8rem;padding:.45rem .9rem;border-radius:1rem;background:linear-gradient(180deg,var(--card-a),var(--card-b));box-shadow:inset 0 0 0 1px var(--line);transition:transform .09s,box-shadow .09s}
.rr-p:before{content:"";position:absolute;left:0;top:0;right:0;bottom:0;border-radius:inherit;background:var(--k);opacity:0;pointer-events:none;transition:opacity .09s}
.rr-p>*{position:relative}
.rr-p>i{flex:none;width:1.05rem;height:1.05rem;margin:0 .3rem;border-radius:.2rem;background:var(--k);transform:rotate(45deg);box-shadow:0 0 .9rem var(--k)}
.rr-p-n{flex:1;min-width:0;display:flex;flex-direction:column;gap:.12rem}
.rr-p-n b{font-family:var(--display);font-weight:400;font-size:1.3rem;line-height:1.1;color:var(--k)}
.rr-p-n small{display:flex;align-items:center;gap:.3rem;color:var(--muted);font-size:.74rem;font-weight:800;line-height:1.15}
.rr-p-n small svg{flex:none;width:.95rem;height:.95rem;color:var(--k)}
.rr-p-n small.ici,.rr-p-n small.ici svg{color:var(--gold)}
.rr-p-v{flex:none;display:flex;flex-direction:column;align-items:flex-end;font-family:var(--display);font-weight:400;font-size:1.25rem;line-height:1.1;text-align:right;white-space:nowrap}
.rr-p-v small{max-width:6.6rem;font-family:Nunito,sans-serif;font-weight:800;font-size:.72rem;line-height:1.15;color:var(--muted);white-space:normal}
.rr-p.ici{box-shadow:inset 0 0 0 2px var(--gold)}
.rr-p.on{transform:translateX(-.5rem);box-shadow:inset 0 0 0 2px var(--k),0 0 1.5rem -.2rem var(--k)}
.rr-p.on:before{opacity:.2}
.rr-p.gagne{animation:rr-gagne .5s ease-in-out 3}

/* Reroll Couleurs : la collection en cartes */
.rr-ban{position:relative;overflow:hidden;display:flex;align-items:center;gap:1.4rem;min-height:11.8rem;padding:1rem 1.4rem;border-radius:1.5rem;background:linear-gradient(180deg,var(--panel-a),var(--panel-b));box-shadow:inset 0 0 0 1px var(--line),0 .45rem 0 rgba(0,0,0,.3)}
.rr-ban:before{content:"";position:absolute;left:-7rem;top:50%;width:32rem;height:32rem;margin-top:-16rem;border-radius:50%;background:radial-gradient(closest-side,var(--c),transparent);opacity:.28;pointer-events:none}
.rr-ban>*{position:relative}
.rr-ban .rr-art{width:8.6rem;height:8.6rem}
.rr-ban-t{flex:1;min-width:0}
.rr-ban-t h2{margin:0;font-family:var(--display);font-weight:400;font-size:3.1rem;line-height:1}
.rr-ban-t p{margin:.45rem 0 0;max-width:36rem;color:var(--muted);font-weight:700;font-size:1rem}
.rr-ban-a{flex:none;width:31rem;display:flex;flex-direction:column;gap:.5rem}
.rr-ban-a>.rr-cta{flex:none}
.rr-res{display:flex;align-items:center;gap:.9rem;padding:.55rem .9rem;border-radius:1rem;background:rgba(0,0,0,.4);box-shadow:inset 0 0 0 2px var(--r),0 0 1.6rem -.3rem var(--r)}
.rr-res.neuf{animation:rr-pop .6s cubic-bezier(.2,1.4,.4,1) both}
.rr-orbe{flex:none;width:3.4rem;height:3.4rem;border-radius:50%;background:radial-gradient(circle at 35% 30%,#fff,var(--k) 46%,rgba(0,0,0,.45) 125%);box-shadow:0 0 1.4rem var(--k)}
.rr-res div{min-width:0;display:flex;flex-direction:column;gap:.05rem}
.rr-res small{color:var(--r);font-weight:900;font-size:.76rem;letter-spacing:.04em;text-transform:uppercase}
.rr-res b{font-family:var(--display);font-weight:400;font-size:1.6rem;line-height:1.1}
.rr-res span{color:var(--muted);font-weight:700;font-size:.85rem}
.rr-res-b{display:flex;gap:.6rem}
.rr-res-b .btn{min-height:3.2rem;padding:0 1.5rem}
.rr-res-b .rr-cta{flex:1;min-height:3.2rem;font-size:1.35rem}
.rr-rang{flex:1 1 auto;display:flex;flex-direction:column;max-height:21rem;margin-top:1.1rem}
.rr-cartes{flex:1;display:grid;grid-template-columns:repeat(13,minmax(0,1fr));gap:.6rem}
.rr-c{position:relative;display:flex;flex-direction:column;align-items:center;gap:.2rem;padding:.4rem .35rem .55rem;border-radius:.95rem;text-align:center;color:var(--text);background:linear-gradient(180deg,var(--card-a),var(--card-b));border:2px solid transparent;box-shadow:inset 0 0 0 1px var(--line);transition:transform .09s,border-color .09s,box-shadow .09s}
.rr-c:disabled{cursor:default}
.rr-c-vis{position:relative;overflow:hidden;flex:1 1 6.2rem;width:100%;min-height:6.2rem;border-radius:.65rem;background:#090c13;display:flex;align-items:center;justify-content:center}
.rr-c-vis i{position:absolute;transition:opacity .09s}
.rr-c-vis.v-tr i{left:-20%;top:50%;width:140%;height:.34rem;margin-top:-.17rem;border-radius:1rem;background:linear-gradient(90deg,transparent,var(--k) 32%,#fff 50%,var(--k) 68%,transparent);transform:rotate(-32deg);box-shadow:0 0 .7rem var(--k),0 0 1.6rem var(--k)}
.rr-c-vis.v-fl i{left:50%;top:50%;width:5.6rem;height:5.6rem;margin:-2.8rem 0 0 -2.8rem;border-radius:50%;background:radial-gradient(closest-side,#fff 0,var(--k) 34%,transparent 62%),repeating-conic-gradient(var(--k) 0deg 9deg,transparent 9deg 30deg);-webkit-mask-image:radial-gradient(closest-side,#000 40%,transparent 96%);mask-image:radial-gradient(closest-side,#000 40%,transparent 96%)}
.rr-c-vis.v-tr.e-arcenciel i,.rr-c-vis.v-tr.e-disco i{background:linear-gradient(90deg,transparent,#ff4d4d 22%,#ffd23f 36%,#35e08a 50%,#2fd3ff 64%,#a35bff 78%,transparent);box-shadow:0 0 1rem rgba(255,255,255,.55)}
.rr-c-vis.v-fl.e-arcenciel i{background:radial-gradient(closest-side,#fff 0,transparent 40%),conic-gradient(#ff4d4d,#ffd23f,#35e08a,#2fd3ff,#a35bff,#ff4d4d)}
.rr-c-vis.v-fl.e-confettis i{background:radial-gradient(circle at 30% 30%,#ff4d6d .3rem,transparent .34rem),radial-gradient(circle at 68% 26%,#2fd3ff .26rem,transparent .3rem),radial-gradient(circle at 76% 64%,#35e08a .3rem,transparent .34rem),radial-gradient(circle at 36% 72%,#a35bff .26rem,transparent .3rem),radial-gradient(circle at 54% 50%,#fff .3rem,transparent .34rem),radial-gradient(circle at 18% 54%,#ffd23f .22rem,transparent .26rem),radial-gradient(circle at 58% 82%,#ff8a1f .22rem,transparent .26rem);-webkit-mask-image:none;mask-image:none}
.rr-c-vis.e-disco i,.rr-orbe.e-disco{animation:rr-disco 1.4s steps(7) infinite}
.rr-orbe.e-arcenciel,.rr-orbe.e-confettis{background:conic-gradient(#ff4d4d,#ffd23f,#35e08a,#2fd3ff,#a35bff,#ff4d4d)}
.rr-c-vis svg{position:relative;width:1.5rem;height:1.5rem;color:rgba(255,255,255,.6)}
.rr-c b{display:flex;align-items:center;min-height:1.9rem;font-weight:900;font-size:.8rem;line-height:1.15}
.rr-c-r{font-size:.7rem;font-weight:900;color:var(--q)}
.rr-c-e{font-size:.68rem;font-weight:800;color:var(--muted)}
.rr-c:not(.o) .rr-c-vis i{opacity:.2}
.rr-c:not(.o) b{color:var(--muted)}
.rr-c.o .rr-c-e{color:var(--green)}
.rr-c.o:hover:not(:disabled){transform:translateY(-.15rem);border-color:var(--trait)}
.rr-c.eq{border-color:var(--gold)}
.rr-c.eq .rr-c-e{color:var(--gold)}
.rr-c.on{z-index:2;transform:scale(1.08);border-color:#fff;box-shadow:0 0 1.5rem var(--k)}
.rr-c.on .rr-c-vis i{opacity:1}
.rr-c.gagne{z-index:2;transform:scale(1.06);border-color:var(--q);box-shadow:0 0 1.7rem var(--q)}
.rr-c.gagne.neuf{animation:rr-carte .9s cubic-bezier(.2,1.4,.4,1) both}
@keyframes rr-flash{0%{transform:scale(.2);opacity:1}55%{opacity:.75}100%{transform:scale(6.5);opacity:0}}
@keyframes rr-eclat{0%{transform:rotate(var(--a)) translateX(1.5rem) scale(1);opacity:1}100%{transform:rotate(var(--a)) translateX(var(--d)) scale(.3);opacity:0}}
@keyframes rr-secoue{0%,100%{transform:translateY(0) rotate(-1.2deg)}50%{transform:translateY(-.5rem) rotate(1.2deg)}}
@keyframes rr-pop{0%{transform:scale(.8)}55%{transform:scale(1.1)}100%{transform:scale(1)}}
@keyframes rr-gagne{50%{filter:brightness(1.45)}}
@keyframes rr-carte{0%{transform:scale(1)}40%{transform:scale(1.25) rotate(-3deg)}70%{transform:scale(1.1) rotate(2deg)}100%{transform:scale(1.06)}}
@keyframes rr-disco{to{filter:hue-rotate(360deg)}}
/* Compteur d'éliminations et Échange : mêmes fiches que les rerolls, sans tirage (sv = service) */
.sv-ico{flex:none;width:5.6rem;height:5.6rem;border-radius:1.4rem;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.4);box-shadow:inset 0 0 0 2px var(--c),0 0 1.8rem -.5rem var(--c);color:var(--c)}
.sv-ico svg{width:3.1rem;height:3.1rem}
.rr-cta svg{width:1.6rem;height:1.6rem}
.rr-cta.encore{animation:rr-sur .9s ease-in-out infinite}
.rr-cta.fait{color:#06281a;background:linear-gradient(180deg,#8af5c2,#2fbf7f);box-shadow:inset 0 2px 0 rgba(255,255,255,.45),0 .3rem 0 #0f6a43,0 .8rem 1.4rem rgba(0,0,0,.35)}
.rr-cta.fait:disabled{filter:none;opacity:.92}
.sv-neuf .rr-flash,.sv-neuf .rr-im.gd img,.sv-neuf .rr-gain,.sv-neuf .ech-a,.sv-neuf .ech-x{animation-delay:var(--e)}
.sv-cpt{display:flex;justify-content:center;gap:.35rem}
.sv-cpt i{display:flex;align-items:center;justify-content:center;width:3.1rem;height:4.1rem;border-radius:.6rem;font-style:normal;font-family:var(--display);font-size:2.9rem;line-height:1;color:var(--c);background:linear-gradient(180deg,#1c1f29,#08090d 49%,#15171f 51%,#0b0c11);box-shadow:inset 0 0 0 1px rgba(255,255,255,.13),0 .25rem 0 rgba(0,0,0,.4);text-shadow:0 0 1rem var(--c)}
.sv-cpt i.z,.sv-cpt.eteint i{color:rgba(255,255,255,.14);text-shadow:none}
.sv-cpt i.m{margin-left:.45rem}
.sv-neuf .sv-cpt i{animation:sv-roule .6s cubic-bezier(.2,1.4,.4,1) both;animation-delay:calc(var(--e) + var(--i)*80ms)}
.rr-scene.sv .rr-gain{gap:.5rem;min-height:6.6rem}
.rr-scene.sv .rr-im.gd{height:17.5rem}
.rr-scene.sv .rr-im.gd .tileZone{width:17.5rem;height:17.5rem}
.sv-pt{display:flex;gap:.8rem;padding:.8rem .9rem;border-radius:1rem;background:linear-gradient(180deg,var(--card-a),var(--card-b));box-shadow:inset 0 0 0 1px var(--line)}
.sv-pt>i{flex:none;width:2rem;height:2rem;border-radius:50%;display:flex;align-items:center;justify-content:center;font-style:normal;font-family:var(--display);font-size:1.1rem;color:#15120b;background:var(--c)}
.sv-pt>div{flex:1;min-width:0;display:flex;flex-direction:column;gap:.2rem}
.sv-pt>div>b{font-family:var(--display);font-weight:400;font-size:1.15rem;line-height:1.2}
.sv-pt>div>span{color:var(--muted);font-size:.84rem;font-weight:700;line-height:1.3}
.sv-hud{display:flex;flex-direction:column;align-items:flex-end;gap:.3rem;margin-top:.5rem;padding:.55rem .65rem .65rem;border-radius:.75rem;background:linear-gradient(135deg,#2c3a2a,#1a2230);box-shadow:inset 0 0 0 1px var(--line)}
.sv-hud small{align-self:flex-start;color:rgba(255,255,255,.6);font-size:.68rem;font-weight:800;letter-spacing:.05em;text-transform:uppercase}
.sv-hud span{display:flex;align-items:baseline;gap:.35rem;padding:.2rem .6rem;border-radius:.35rem;background:rgba(15,15,20,.94);color:#fff;font-size:.74rem;font-weight:700}
.sv-hud b{font-weight:900;font-size:1.15rem;color:#ffb155}
.sv-hud .m b{font-size:1.9rem;line-height:1.1;color:#fff}
.sv-top{display:flex;flex-direction:column;gap:.3rem;margin-top:auto;padding:.8rem .9rem;border-radius:1rem;background:rgba(0,0,0,.28);box-shadow:inset 0 0 0 1px var(--line)}
.sv-top h4{margin:0 0 .15rem;display:flex;align-items:baseline;justify-content:space-between;gap:.6rem;font-family:var(--display);font-weight:400;font-size:1.15rem}
.sv-top h4 span{font-family:Nunito,sans-serif;color:var(--muted);font-size:.8rem;font-weight:800}
.sv-top p{margin:0;display:flex;justify-content:space-between;gap:.6rem;font-weight:800;font-size:.88rem}
.sv-top p span{min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.sv-top p b{flex:none;color:var(--c)}
.sv-top p.rien{color:var(--muted);font-weight:700;font-size:.84rem}
.rr-f.ech{grid-template-columns:20.5rem minmax(0,1fr) 20.5rem}
.rr-plateau.ech-pl{flex-direction:row;align-items:stretch;gap:0}
.rr-plateau.ech-pl .rr-flash{top:50%}
.ech-a{position:relative;flex:1 1 0;min-width:0;display:flex;flex-direction:column;align-items:center;gap:.35rem;padding:.8rem .8rem .9rem;border-radius:1.2rem;background:rgba(0,0,0,.3);box-shadow:inset 0 0 0 1px var(--line)}
.ech-a.vide{justify-content:center;gap:.5rem;padding:1rem;border:2px dashed var(--line);box-shadow:none;background:rgba(0,0,0,.16);color:var(--muted);text-align:center;font-size:.9rem;font-weight:700}
.ech-a.vide>svg{width:4.5rem;height:4.5rem;opacity:.35}
.ech-a.vide>b{font-family:var(--display);font-weight:400;font-size:1.35rem;color:var(--text)}
.ech-a.vide .ech-role{position:absolute;left:0;right:0;top:.8rem}
.ech-role{color:var(--c);font-size:.74rem;font-weight:900;letter-spacing:.08em;text-transform:uppercase}
.ech-a h4{margin:0;max-width:100%;font-family:var(--display);font-weight:400;font-size:1.7rem;line-height:1.15;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.rr-im.md{width:100%;max-width:26rem;flex:1 1 9rem;min-height:9rem}
.rr-im.md img{position:absolute;left:0;top:0}
.rr-im.md .tileZone{width:10.5rem;height:10.5rem}
.rr-im.md svg{width:4.5rem;height:4.5rem;opacity:.35}
.ech-ls{align-self:stretch;display:flex;flex-direction:column;gap:.35rem;margin-top:.4rem}
.ech-l{display:grid;grid-template-columns:minmax(0,1.2fr) minmax(0,1fr) 1.1rem minmax(0,1fr);align-items:center;gap:.35rem;min-height:2.9rem;padding:.3rem .8rem;border-radius:.7rem;background:rgba(0,0,0,.3);font-size:.95rem;font-weight:800}
.ech-l>span{min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ech-l>.av{color:var(--muted);text-align:right}
.ech-l>i{display:flex;align-items:center;justify-content:center;color:var(--muted)}
.ech-l>i svg{width:1rem;height:1rem}
.ech-l>b{min-width:0;font-family:var(--display);font-weight:400;font-size:1.3rem;line-height:1.1;color:var(--k);text-align:right;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.ech-l.rien>b{color:var(--muted);opacity:.6}
.ech-l.cap{min-height:0;padding-top:0;padding-bottom:0;background:none;color:var(--muted);font-size:.68rem;letter-spacing:.05em;text-transform:uppercase}
.ech-l.cap>span{text-align:right}
.ech-l.cap>b{font-family:Nunito,sans-serif;font-weight:800;font-size:.68rem;color:var(--muted)}
.ech-x{flex:none;align-self:center;z-index:1;width:4rem;height:4rem;margin:0 -.7rem;border-radius:50%;display:flex;align-items:center;justify-content:center;background:#0c0f16;box-shadow:inset 0 0 0 2px var(--c),0 0 1.6rem -.3rem var(--c);color:var(--c)}
.ech-x svg{width:2.1rem;height:2.1rem}
.ech-x.ok{color:#06281a;background:linear-gradient(180deg,#8af5c2,#2fbf7f);box-shadow:0 0 1.8rem -.2rem #2fbf7f}
.rr-scene.tire .ech-x svg{animation:cm-tourne .8s linear infinite}
.rr-scene.neuf .ech-a{animation:rr-pop .6s cubic-bezier(.2,1.4,.4,1) both}
.rr-scene.neuf .ech-x{animation:rr-pop .7s cubic-bezier(.2,1.4,.4,1) both}
@keyframes rr-sur{50%{box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 .3rem 0 var(--act-o),0 0 0 .4rem rgba(255,255,255,.3),0 .8rem 1.4rem rgba(0,0,0,.35)}}
@keyframes sv-roule{0%{transform:translateY(-1.3rem) scaleY(.2);opacity:0}100%{transform:none;opacity:1}}
/* Rerolls gratuits (donnés par le gérant) et Options du gérant, sous la liste des rerolls (11/12/2026) */
.rr-gratuit{color:var(--green);font-family:var(--display);font-weight:400}
.cmh-prix .rr-gratuit{font-size:1.05em}
.adm-sec{margin-top:1.6rem}
.adm-ouvrir{gap:.5rem}
.adm{margin-top:.8rem;padding:1.1rem 1.2rem;border-radius:1.2rem;background:rgba(0,0,0,.32);border:2px solid var(--trait)}
.adm-tete{display:flex;align-items:center;gap:1rem;margin-bottom:1rem}
.adm-tete h3{display:flex;align-items:center;gap:.5rem;margin:0;font-family:var(--display);font-weight:400;font-size:1.4rem}
.adm-tete h3 svg{width:1.3rem;height:1.3rem}
.adm-tete>span{flex:1;color:var(--muted);font-size:.9rem}
.adm-cols{display:grid;grid-template-columns:1fr 1.15fr;gap:1.3rem;align-items:start}
.adm-j{display:flex;flex-direction:column;gap:.35rem;max-height:24rem;overflow-y:auto;padding-right:.35rem}
.adm-p{display:flex;justify-content:space-between;align-items:center;gap:.8rem;padding:.6rem .85rem;border-radius:.75rem;text-align:left;color:var(--text);background:rgba(255,255,255,.05);border:1px solid transparent;transition:background .12s}
.adm-p:hover{background:rgba(255,255,255,.1)}
.adm-p.on{border-color:var(--gold);background:rgba(255,201,60,.13)}
.adm-p b{min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.adm-p span{flex:none;color:var(--muted);font-size:.85rem}
.adm-a{display:flex;flex-direction:column;gap:.55rem}
.adm-l{margin-top:.35rem;color:var(--muted);font-size:.9rem}
.adm-l b{color:var(--text)}
.adm-n{display:flex;flex-wrap:wrap;gap:.4rem}
.adm-a>.btn{justify-content:center;min-height:2.7rem}
.adm-conf{animation:admPulse .7s ease-in-out infinite alternate}
@keyframes admPulse{from{filter:brightness(1)}to{filter:brightness(1.28)}}
.adm-msg{margin:.3rem 0 0;font-size:.92rem;color:var(--muted)}
.adm-msg.ok{color:var(--green)}
.adm-msg.err{color:#ff6b6b}
/* Vignettes de reroll : le nombre de gratuits remplace le prix */
.cmh-prix.gr{color:var(--green);box-shadow:inset 0 0 0 2px var(--green),0 0 1rem rgba(0,0,0,.3)}
.cmh-prix.gr svg{width:1.05rem;height:1.05rem}
.cmh:hover .cmh-prix.gr{background:var(--green);color:#0b1a10}
/* Options : compteur du joueur choisi, en direct */
.adm-choisi{display:flex;align-items:center;justify-content:space-between;gap:.8rem;margin:.2rem 0 .1rem;font-size:.9rem;color:var(--muted)}
.adm-choisi b{color:var(--text)}
.adm-cpt{display:inline-flex;align-items:center;gap:.35rem;padding:.3rem .7rem;border-radius:.6rem;background:rgba(255,255,255,.06);color:var(--muted);font-weight:800;white-space:nowrap}
.adm-cpt svg{width:.95rem;height:.95rem}
.adm-cpt b{font-family:var(--display);font-weight:400;font-size:1.15rem;color:var(--text)}
.adm-cpt.ok{background:rgba(70,200,120,.14);color:var(--green)}
.adm-cpt.ok b{color:var(--green)}
/* Options : rerolls payés par joueur, tri */
.adm-r{font-style:normal;color:var(--gold);font-weight:900}
.adm-r.zero{color:var(--muted);font-weight:800}
.adm-sep{font-style:normal;margin:0 .45rem;color:var(--muted)}
.adm-tri{display:flex;align-items:center;gap:.35rem;margin-left:auto;margin-right:.6rem;font-size:.8rem;color:var(--muted);font-weight:800}
.adm-tri .puce{font-size:.78rem}

/* Reroll : Légendaire au choix (jauge des points, page Reroll) et derniers gros tirages (app-ingame.js, vPoints / vGains)
   --k = couleur de la rareté (Légendaire pour la jauge, celle du tirage pour une ligne) */
.pts{position:relative;overflow:hidden;display:flex;align-items:center;gap:1.1rem;margin-top:1.1rem;padding:1rem 1.3rem;border-radius:1.2rem;background:linear-gradient(180deg,var(--card-a),var(--card-b));box-shadow:inset 0 0 0 1px var(--line)}
.pts:before{content:"";position:absolute;left:0;top:0;bottom:0;width:22rem;background:linear-gradient(90deg,var(--k),transparent);opacity:.13;pointer-events:none}
.pts>*{position:relative}
.pts.pret{box-shadow:inset 0 0 0 2px var(--k),0 0 1.6rem -.4rem var(--k)}
.pts-ico{flex:none;width:3.4rem;height:3.4rem;display:flex;align-items:center;justify-content:center;border-radius:1rem;color:var(--k);background:rgba(0,0,0,.3);box-shadow:inset 0 0 0 1px var(--line)}
.pts-ico svg{width:1.9rem;height:1.9rem}
.pts-t{flex:1;min-width:0;display:flex;flex-direction:column;gap:.25rem}
.pts-t b{font-family:var(--display);font-weight:400;font-size:1.35rem;color:var(--k)}
.pts-t span{color:var(--muted);font-size:.84rem;font-weight:700}
.pts-t .pts-barre{display:block;height:.6rem;margin-top:.3rem;border-radius:99rem;background:rgba(0,0,0,.4);box-shadow:inset 0 0 0 1px var(--line);overflow:hidden}
.pts-barre i{display:block;height:100%;border-radius:99rem;background:linear-gradient(90deg,var(--gold),var(--k));box-shadow:0 0 .8rem var(--k)}
.pts-n{flex:none;display:flex;flex-direction:column;align-items:flex-end;min-width:7rem}
.pts-n b{font-family:var(--display);font-weight:400;font-size:1.9rem;line-height:1;color:var(--gold)}
.pts-n small{color:var(--muted);font-size:.78rem;font-weight:800}
.pts .btn{flex:none}

.gn{display:grid;grid-template-columns:1fr 1fr;gap:.6rem;margin-top:.5rem}
.gn-l{position:relative;overflow:hidden;display:flex;align-items:center;gap:.8rem;padding:.55rem .9rem .55rem .55rem;border-radius:1rem;background:linear-gradient(180deg,var(--card-a),var(--card-b));box-shadow:inset 0 0 0 1px var(--line)}
.gn-l:before{content:"";position:absolute;left:0;top:0;bottom:0;width:.3rem;background:var(--k);box-shadow:0 0 1rem var(--k)}
.gn-av{position:relative;flex:none;width:2.9rem;height:2.9rem;margin-left:.25rem;display:flex;align-items:center;justify-content:center;border-radius:.75rem;overflow:hidden;background:rgba(0,0,0,.4);box-shadow:0 0 0 2px var(--k)}
.gn-av b{font-family:var(--display);font-weight:400;font-size:1.3rem;color:var(--k)}
.gn-av img{position:absolute;left:0;top:0;width:100%;height:100%;object-fit:cover}
.gn-t{flex:1;min-width:0;display:flex;flex-direction:column;gap:.1rem}
.gn-t b{font-family:var(--display);font-weight:400;font-size:1.1rem;line-height:1.15;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.gn-t span{color:var(--muted);font-size:.8rem;font-weight:800;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.gn-r{flex:none;display:flex;flex-direction:column;align-items:flex-end;text-align:right}
.gn-r b{font-family:var(--display);font-weight:400;font-size:1.1rem;color:var(--k);text-shadow:0 0 .8rem var(--k)}
.gn-r small{color:var(--muted);font-size:.72rem;font-weight:800;white-space:nowrap}

/* Fiche Légendaire au choix (vChoix) : les 4 améliorations sont des boutons */
.chx-t{width:100%;text-align:left;color:var(--text);cursor:pointer}
.chx-t:hover:not(:disabled):not(.on):before{opacity:.08}
.chx-t:disabled{cursor:default}
.chx-t.bloque{opacity:.55}
.chx-t.bloque .rr-p-v{font-size:1rem;color:var(--muted)}

/* Caisse Couteaux CS (addon sunseteasy_caisse_couteaux) : éventail de couteaux, vitrine par rareté, roulette HTML */
.cc-evt{position:relative;display:block;width:100%;height:100%;transition:transform .2s}
.cc-evt img{position:absolute;top:8%;height:84%;width:auto;left:50%;transform:translateX(-50%);filter:drop-shadow(0 .7rem .9rem rgba(0,0,0,.55))}
.cc-evt img.g{height:74%;top:14%;transform:translateX(-50%) translateX(-34%) rotate(-24deg)}
.cc-evt img.d{height:74%;top:14%;transform:translateX(-50%) translateX(30%) rotate(22deg) scaleX(-1)}
.cc-evt img.m{z-index:2}
.cmh:hover .cc-evt{transform:translateY(-.35rem) scale(1.05)}
.cm-grand .cc-evt{width:88%;height:88%}
.cc-coll{display:flex;align-items:center;gap:.7rem;margin-top:.8rem;font-size:.86rem;font-weight:800;color:var(--muted)}
.cc-coll b{color:var(--text);font-family:var(--display);font-weight:400;font-size:1.15rem}
.cc-prog{flex:1;max-width:18rem;height:.7rem;border-radius:99rem;background:rgba(0,0,0,.4);border:1px solid var(--line);overflow:hidden}
.cc-prog i{display:block;height:100%;border-radius:99rem;background:linear-gradient(90deg,var(--gold),var(--orange));box-shadow:inset 0 2px 0 rgba(255,255,255,.35)}
.cc-rars{display:flex;flex-wrap:wrap;gap:.35rem;margin-top:.8rem}
.cc-rars span{display:inline-flex;align-items:center;gap:.35rem;padding:.22rem .65rem;border-radius:99rem;background:rgba(0,0,0,.3);border:1px solid var(--c);font-size:.76rem;font-weight:900;color:var(--c)}
.cc-rars i{width:.55rem;height:.55rem;border-radius:50%;background:var(--c);box-shadow:0 0 .45rem var(--c)}
.cc-rars em{font-style:normal;color:var(--muted);font-weight:800}
.cc-cta{margin-top:1rem}
.cc-charge{color:var(--muted);font-weight:800;animation:cm-pouls 1.4s ease-in-out infinite}
.cc-fini{display:flex;align-items:center;gap:.6rem;padding:.8rem 1.1rem;border-radius:1rem;background:rgba(150,232,106,.12);border:1px solid var(--green);font-weight:900;color:var(--green)}
.cc-fini svg{width:1.3rem;height:1.3rem;flex:none}
.cc-gr{margin-top:1.1rem}
.cc-grt{display:flex;align-items:center;gap:.6rem;margin-bottom:.55rem}
.cc-grt i{width:.8rem;height:.8rem;border-radius:50%;background:var(--c);box-shadow:0 0 .6rem var(--c)}
.cc-grt b{font-family:var(--display);font-weight:400;font-size:1.25rem;color:var(--c);text-shadow:0 .12rem 0 rgba(0,0,0,.35)}
.cc-grt span{font-size:.8rem;font-weight:800;color:var(--muted)}
.cc-grt em{font-style:normal;margin-left:auto;font-size:.76rem;font-weight:900;color:var(--gold);display:inline-flex;align-items:center;gap:.3rem}
.cc-grt em svg{width:.9rem;height:.9rem}
.cc-gri{dis]==]

